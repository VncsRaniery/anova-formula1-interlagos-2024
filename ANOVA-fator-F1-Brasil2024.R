# 1. Pacotes e Coleta de Dados
# install.packages(c("f1dataR", "dplyr", "car", "ggplot2", "knitr"))
library(f1dataR); library(dplyr); library(car); library(ggplot2); library(knitr)

voltas <- load_laps(season = 2024, round = 21) # Dados GP Brasil 2024
head(voltas[, c("driver_id", "lap", "time_sec")], 6)

# 2. Limpeza e Tratamento de Outliers (remove 15% piores voltas de cada piloto)
pilotos_alvo <- c("max_verstappen", "ocon", "gasly")

dados_limpos <- voltas %>%
  filter(driver_id %in% pilotos_alvo, !is.na(time_sec)) %>%
  group_by(driver_id) %>%
  filter(time_sec < quantile(time_sec, 0.85)) %>%
  ungroup() %>%
  mutate(piloto = factor(driver_id,
                         levels = c("max_verstappen", "ocon", "gasly"),
                         labels = c("Max Verstappen", "Esteban Ocon", "Pierre Gasly")))

# 3. Estatística Descritiva e Boxplot
resumo_descritivo <- dados_limpos %>%
  group_by(Piloto = piloto) %>%
  summarise(
    `Nº Voltas (n)` = n(),
    `Média (s)` = round(mean(time_sec), 3),
    `Desvio Padrão (s)` = round(sd(time_sec), 3),
    `Mediana (s)` = round(median(time_sec), 3),
    `Mínimo (s)` = round(min(time_sec), 3),
    `Máximo (s)` = round(max(time_sec), 3)
  )
print(kable(resumo_descritivo, caption = "Estatísticas Descritivas - GP Brasil 2024"))

grafico_boxplot <- ggplot(dados_limpos, aes(x = piloto, y = time_sec, fill = piloto)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.size = 2.5) +
  stat_summary(fun = mean, geom = "point", shape = 18, size = 4, color = "black") +
  scale_fill_manual(values = c("#1E41FF", "#FF87BC", "#0090FF")) +
  labs(title = "Tempos de Volta Limpos — GP Brasil 2024",
       subtitle = "Losangos: média | Linhas centrais: mediana",
       x = "Piloto", y = "Tempo (s)") +
  theme_minimal(base_size = 11) +
  theme(legend.position = "none", plot.title = element_text(face = "bold"))
print(grafico_boxplot)

# 4. ANOVA de Um Fator e R²
modelo_anova <- aov(time_sec ~ piloto, data = dados_limpos)
print(summary(modelo_anova))

r2 <- summary.lm(modelo_anova)$r.squared
cat(sprintf("\nR²: %.4f (%.2f%%)\n", r2, r2 * 100))

# 5. Teste Post-Hoc de Tukey (Comparações Múltiplas)
resultado_tukey <- TukeyHSD(modelo_anova, conf.level = 0.95)
print(resultado_tukey)

par(mar = c(5, 14, 4, 2))
plot(resultado_tukey, las = 1, col = "#003366", cex.axis = 0.85)
par(mar = c(5, 4, 4, 2) + 0.1)

# 6. Diagnóstico de Pressupostos (Normalidade e Homoscedasticidade)
print(shapiro.test(residuals(modelo_anova)))              # Normalidade dos resíduos
print(leveneTest(time_sec ~ piloto, data = dados_limpos)) # Homoscedasticidade (robusto)
print(bartlett.test(time_sec ~ piloto, data = dados_limpos)) # Homoscedasticidade (clássico)

par(mfrow = c(2, 2))
plot(modelo_anova, which = 1:4) # Gráficos diagnósticos
par(mfrow = c(1, 1))

# 7. Alternativa Não Paramétrica (Kruskal-Wallis)
print(kruskal.test(time_sec ~ piloto, data = dados_limpos))