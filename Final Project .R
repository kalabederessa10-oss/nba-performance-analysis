

# Step 1: Load the packages I need
library(tidyverse)   # used for cleaning data and making charts
library(ggplot2)     # used for making charts
library(broom)       # used to make regression results easier to read


# Step 2: Load the data
df_raw <- read_csv("C:/Users/kalab/Downloads/archive/NBA Player Stats(1950 - 2022).csv")


# Step 3: Clean and filter the data

df <- df_raw %>%
  # Only keep seasons from 1974 and later
  filter(Season >= 1974) %>%

  # Remove extra columns that came with the file but aren't needed
  select(-any_of(c("Unnamed: 0.1", "Unnamed: 0", "...1"))) %>%

  # Some players have combo positions like "PF-SF" -- simplify to one position
  mutate(Pos = case_when(
    str_detect(Pos, "^PG") ~ "PG",
    str_detect(Pos, "^SG") ~ "SG",
    str_detect(Pos, "^SF") ~ "SF",
    str_detect(Pos, "^PF") ~ "PF",
    str_detect(Pos, "^C")  ~ "C",
    str_detect(Pos, "^G")  ~ "SG",
    str_detect(Pos, "^F")  ~ "SF",
    TRUE ~ NA_character_
  )) %>%

  # Only keep players who played at least 10 games
  filter(G >= 10) %>%

  # The raw data has season totals divide by games played to get per-game numbers
  mutate(PTS_pg = PTS / G,
         AST_pg = AST / G,
         TRB_pg = TRB / G,
         STL_pg = STL / G,
         BLK_pg = BLK / G,
         TOV_pg = TOV / G,
         MP_pg  = MP  / G) %>%

  # Remove rows where key stats are missing
  filter(!is.na(PTS_pg), !is.na(`FG%`), !is.na(MP_pg), !is.na(Pos))


# Step 4: Check that the data looks right
cat("Rows after cleaning:", nrow(df), "\n")
cat("Seasons covered:", min(df$Season), "to", max(df$Season), "\n")
cat("Positions:", paste(unique(df$Pos), collapse = ", "), "\n")

glimpse(df)
summary(df[, c("PTS_pg", "FG%", "eFG%", "3P%", "AST_pg",
               "TRB_pg", "STL_pg", "BLK_pg", "TOV_pg", "MP_pg")])


# Step 5: Make some exploratory charts to understand the data


# Chart 1: How are points per game spread out across all players?
ggplot(df, aes(x = PTS_pg)) +
  geom_histogram(binwidth = 1, fill = "#2563EB", color = "white", alpha = 0.85) +
  geom_vline(xintercept = mean(df$PTS_pg), color = "red",
             linetype = "dashed", linewidth = 0.8) +
  annotate("text", x = mean(df$PTS_pg) + 2, y = 1500,
           label = paste0("Mean: ", round(mean(df$PTS_pg), 1), " PPG"),
           color = "red", size = 3.5) +
  labs(title = "Distribution of NBA Points Per Game (1974-2022)",
       subtitle = "Most players score between 5 and 15 PPG; elite scorers are rare",
       x = "Points Per Game", y = "Number of Player-Seasons") +
  theme_minimal(base_size = 13)

ggsave("fig1_pts_distribution.png", width = 8, height = 5, dpi = 300)
cat("Figure 1 saved.\n")


# Chart 2: Which position scores the most on average?
df %>%
  group_by(Pos) %>%
  summarise(avg_pts = mean(PTS_pg),
            se = sd(PTS_pg) / sqrt(n())) %>%
  mutate(Pos = fct_reorder(Pos, avg_pts)) %>%
  ggplot(aes(x = Pos, y = avg_pts, fill = Pos)) +
  geom_col(alpha = 0.85, show.legend = FALSE) +
  geom_errorbar(aes(ymin = avg_pts - se, ymax = avg_pts + se), width = 0.3) +
  scale_fill_brewer(palette = "Blues", direction = 1) +
  labs(title = "Average Points Per Game by Position (1974-2022)",
       subtitle = "Error bars show standard error",
       x = "Position", y = "Average Points Per Game") +
  theme_minimal(base_size = 13)

ggsave("fig2_pts_by_position.png", width = 7, height = 5, dpi = 300)
cat("Figure 2 saved.\n")


# Chart 3: Which stats are most related to scoring?
cor_vars <- df %>%
  select(PTS_pg, MP_pg, `FG%`, `FT%`, AST_pg, TRB_pg, STL_pg, BLK_pg) %>%
  drop_na()

correlations <- cor(cor_vars)[,"PTS_pg"] %>%
  as.data.frame() %>%
  rownames_to_column("Variable") %>%
  rename(Correlation = ".") %>%
  filter(Variable != "PTS_pg") %>%
  mutate(Direction = ifelse(Correlation > 0, "Positive", "Negative"),
         Variable = fct_reorder(Variable, Correlation))

ggplot(correlations, aes(x = Variable, y = Correlation, fill = Direction)) +
  geom_col(alpha = 0.85, show.legend = FALSE) +
  scale_fill_manual(values = c("Positive" = "#2563EB", "Negative" = "#DC2626")) +
  coord_flip() +
  labs(title = "Correlation of Player Stats with Points Per Game",
       subtitle = "Minutes played and FG% are most strongly associated with scoring",
       x = "", y = "Correlation with PPG") +
  theme_minimal(base_size = 13)

ggsave("fig3_correlations.png", width = 7, height = 5, dpi = 300)
cat("Figure 3 saved.\n")



# Step 6: Research Question 1 -- What predicts points per game?


# Only use seasons from 1980+ because turnover and 3-point data are missing before that
df_reg <- df %>%
  filter(Season >= 1980) %>%
  drop_na(PTS_pg, MP_pg, `FG%`, `FT%`, `3P%`, AST_pg,
          TRB_pg, STL_pg, BLK_pg, TOV_pg)

cat("Number of player-seasons used in regression:", nrow(df_reg), "\n")

# Run a regression to see which stats predict points per game
model <- lm(PTS_pg ~ MP_pg + `FG%` + `FT%` + `3P%` +
              AST_pg + TRB_pg + STL_pg + BLK_pg + TOV_pg,
            data = df_reg)

cat("\n=== REGRESSION RESULTS: Predictors of Points Per Game ===\n")
print(summary(model))

# Make the results easier to read
tidy_model <- tidy(model) %>%
  mutate(across(where(is.numeric), ~round(., 4))) %>%
  arrange(p.value)

cat("\n=== REGRESSION TABLE (sorted from most to least significant) ===\n")
print(tidy_model)

cat("\nR-squared:", round(summary(model)$r.squared, 4), "\n")
cat("Adjusted R-squared:", round(summary(model)$adj.r.squared, 4), "\n")


# Chart 4: Show which predictors matter most (and which are not significant)
tidy_model %>%
  filter(term != "(Intercept)") %>%
  mutate(term = fct_reorder(term, estimate),
         Significant = ifelse(p.value < 0.05, "Yes", "No")) %>%
  ggplot(aes(x = term, y = estimate, fill = Significant)) +
  geom_col(alpha = 0.85) +
  geom_errorbar(aes(ymin = estimate - 1.96 * std.error,
                    ymax = estimate + 1.96 * std.error), width = 0.3) +
  scale_fill_manual(values = c("Yes" = "#2563EB", "No" = "#9CA3AF")) +
  coord_flip() +
  labs(title = "Regression Coefficients: Predictors of Points Per Game",
       subtitle = "Blue bars are statistically significant (p < 0.05)",
       x = "", y = "Coefficient Estimate",
       fill = "Significant?") +
  theme_minimal(base_size = 13)

ggsave("fig4_regression_coefficients.png", width = 8, height = 5, dpi = 300)
cat("Figure 4 saved.\n")


# Chart 5: Compare what the model predicted vs what actually happened
df_reg$predicted <- predict(model, df_reg)

ggplot(df_reg, aes(x = predicted, y = PTS_pg)) +
  geom_point(alpha = 0.15, color = "#2563EB", size = 0.8) +
  geom_abline(slope = 1, intercept = 0, color = "red",
              linetype = "dashed", linewidth = 0.8) +
  labs(title = "Actual vs. Predicted Points Per Game",
       subtitle = paste0("R-squared = ", round(summary(model)$r.squared, 3),
                         " -- model explains most variation in scoring"),
       x = "Predicted PPG", y = "Actual PPG") +
  theme_minimal(base_size = 13)

ggsave("fig5_actual_vs_predicted.png", width = 7, height = 5, dpi = 300)
cat("Figure 5 saved.\n")



# Step 7: Research Question 2 -- How has shooting changed over time?


# Only use 1980+ since 3-point data starts then
df_shoot <- df %>%
  filter(Season >= 1980) %>%
  drop_na(`eFG%`, `3P%`)


# Chart 6: Show how shooting efficiency changed for each position over time
# eFG% is a better measure than FG% because it gives extra credit for 3-pointers
df_shoot %>%
  group_by(Season, Pos) %>%
  summarise(avg_efg = mean(`eFG%`, na.rm = TRUE), .groups = "drop") %>%
  ggplot(aes(x = Season, y = avg_efg, color = Pos)) +
  geom_line(linewidth = 0.9, alpha = 0.85) +
  geom_smooth(method = "loess", se = FALSE, linetype = "dashed",
              linewidth = 0.5, alpha = 0.5) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Shooting Efficiency (eFG%) by Position Over Time (1980-2022)",
       subtitle = "All positions have improved; the gap between positions has narrowed",
       x = "Season", y = "Effective Field Goal % (eFG%)",
       color = "Position") +
  theme_minimal(base_size = 13)

ggsave("fig6_efg_by_position_over_time.png", width = 9, height = 5, dpi = 300)
cat("Figure 6 saved.\n")


# Chart 7: Show how 3-point shooting changed for each position over time
df_shoot %>%
  group_by(Season, Pos) %>%
  summarise(avg_3p = mean(`3P%`, na.rm = TRUE), .groups = "drop") %>%
  ggplot(aes(x = Season, y = avg_3p, color = Pos)) +
  geom_line(linewidth = 0.9, alpha = 0.85) +
  geom_smooth(method = "loess", se = FALSE, linetype = "dashed",
              linewidth = 0.5, alpha = 0.5) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "3-Point Shooting % by Position Over Time (1980-2022)",
       subtitle = "Centers have dramatically improved 3P% in the modern era",
       x = "Season", y = "3-Point Field Goal %",
       color = "Position") +
  theme_minimal(base_size = 13)

ggsave("fig7_3p_by_position_over_time.png", width = 9, height = 5, dpi = 300)
cat("Figure 7 saved.\n")


# Chart 8: Compare shooting efficiency by position across different decades
df_shoot %>%
  mutate(Era = case_when(
    Season < 1990 ~ "1980s",
    Season < 2000 ~ "1990s",
    Season < 2010 ~ "2000s",
    TRUE          ~ "2010s-2022"
  )) %>%
  ggplot(aes(x = Pos, y = `eFG%`, fill = Era)) +
  geom_boxplot(alpha = 0.75, outlier.size = 0.5) +
  scale_fill_brewer(palette = "Blues") +
  labs(title = "Shooting Efficiency (eFG%) by Position and Era",
       subtitle = "Efficiency has risen across all positions over every decade",
       x = "Position", y = "Effective Field Goal % (eFG%)",
       fill = "Era") +
  theme_minimal(base_size = 13)

ggsave("fig8_efg_boxplot_era.png", width = 9, height = 5, dpi = 300)
cat("Figure 8 saved.\n")



# Step 8: Print the main conclusions


cat("\n")
cat("============================================================\n")
cat("CONCLUSIONS\n")
cat("============================================================\n")

cat("\nRQ1: Which statistics best predict points per game?\n")
cat("-----------------------------------------------------\n")
cat("The regression model explains", round(summary(model)$r.squared * 100, 1),
    "% of variation in PPG (R-squared =", round(summary(model)$r.squared, 3), ").\n")
cat("The strongest predictors of scoring are:\n")
cat("  1. Minutes per game: more time on the court means more chances to score\n")
cat("  2. Field goal %: players who shoot well score more\n")
cat("  3. Free throw %: players who make their free throws score more\n")
cat("  4. Turnovers per game: players who score a lot also turn it over more\n")
cat("  5. Assists per game: playmakers tend to also be good scorers\n")

cat("\nRQ2: How has shooting efficiency changed by position over time?\n")
cat("--------------------------------------------------------------\n")
cat("Shooting efficiency has gone up for all positions from 1980 to 2022.\n")
cat("The biggest change is centers -- they almost never shot threes in the 1980s\n")
cat("but now hit over 30% from three. This is the modern stretch big.\n")
cat("Guards still shoot the most threes, but every position has gotten better.\n")
cat("The NBA is now more focused on 3-point shooting than ever before.\n")
cat("============================================================\n")
