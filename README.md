# NBA Player Performance Analysis (1974–2022)
**ECON 4970: Introduction to Data Science for Economists**
Georgia State University | Spring 2026

---

## Motivation

Basketball has become one of the most data-rich sports in the world. With decades of player statistics now publicly available, we can use data science tools to move beyond traditional box score narratives and rigorously identify what actually drives individual player success. This project analyzes NBA player performance data from 1974 to 2022 to answer two research questions rooted in both sports analytics and economic reasoning about productivity and specialization.

---

## Research Questions

1. **Which performance statistics are the strongest predictors of a player's points per game?**
2. **How does shooting efficiency vary by player position, and has it changed over time?**

---

## Data

**Source:** [NBA Players & Team Data — Kaggle (Logan Lauton)](https://www.kaggle.com/datasets/loganlauton/nba-players-and-team-data)

The dataset was scraped from Basketball Reference and covers per-game and advanced statistics for NBA players across seasons from 1950 to 2022. For this analysis, we restrict the sample to **1974–2022** to ensure complete availability of steals, blocks, and rebounding data, and to **1980–2022** for analyses involving 3-point shooting (the 3-point line was introduced in 1979–80).

**Files used:**
- `NBA Player Stats(1950 - 2022).csv` — season-level per-game and shooting statistics for every player

**Key variables:**
| Variable | Description |
|---|---|
| `PTS_pg` | Points per game (season total / games played) |
| `FG%` | Field goal percentage |
| `eFG%` | Effective field goal % (adjusts for 3-pointers being worth more) |
| `3P%` | 3-point field goal percentage |
| `FT%` | Free throw percentage |
| `MP_pg` | Minutes per game |
| `AST_pg` | Assists per game |
| `TRB_pg` | Rebounds per game |
| `TOV_pg` | Turnovers per game |
| `STL_pg` | Steals per game |
| `BLK_pg` | Blocks per game |
| `Pos` | Player position (PG, SG, SF, PF, C) |
| `Season` | NBA season year |

After filtering to players with at least 10 games played and dropping rows with missing key variables, the cleaned dataset contains **21,555 player-seasons**.

---

## Analysis & Results

### Exploratory Data Analysis

**Figure 1: Distribution of Points Per Game (1974–2022)**

![Figure 1](fig1_pts_distribution.png)

The distribution of points per game is right-skewed — most NBA players score between 5 and 15 PPG, while elite scorers above 25 PPG are rare. The average across all player-seasons is 8.8 PPG.

---

**Figure 2: Average Points Per Game by Position**

![Figure 2](fig2_pts_by_position.png)

Shooting guards and small forwards tend to score the most, while centers and point guards score less on average. However, the differences are relatively modest — position alone is a weak predictor of scoring.

---

**Figure 3: Correlation of Statistics with Points Per Game**

![Figure 3](fig3_correlations.png)

Minutes per game has the strongest raw correlation with scoring, followed by FG% and FT%. This motivates the regression analysis below.

---

### RQ1: Predictors of Points Per Game

We estimate a multiple linear regression model predicting points per game using nine performance statistics for the 1980–2022 sample (n = 17,254 player-seasons):

**Model:** `PTS_pg ~ MP_pg + FG% + FT% + 3P% + AST_pg + TRB_pg + STL_pg + BLK_pg + TOV_pg`

**Figure 4: Regression Coefficients**

![Figure 4](fig4_regression_coefficients.png)

All nine predictors are statistically significant (p < 0.05). Key findings:

| Predictor | Coefficient | Interpretation |
|---|---|---|
| Minutes per game | +0.379 | Each extra minute per game adds ~0.38 PPG |
| FG% | +7.487 | A 10-point improvement in FG% adds ~0.75 PPG |
| FT% | +4.576 | Better free throw shooters score more |
| 3P% | +2.442 | Three-point efficiency is a meaningful scoring driver |
| TOV per game | +3.382 | High-usage scorers turn it over more but score much more |
| AST per game | −0.532 | Playmakers sacrifice personal scoring for assists |
| STL per game | −0.356 | Defensive specialists tend to score less |
| TRB per game | −0.041 | Rebounders score slightly less |
| BLK per game | −0.150 | Shot-blockers (usually big men) score less |

**Figure 5: Actual vs. Predicted Points Per Game**

![Figure 5](fig5_actual_vs_predicted.png)

The model fits the data closely, with an **R² = 0.844** — meaning it explains 84.4% of the variation in individual scoring. The model performs well across the full range of scorers, with some underprediction at the very elite level (30+ PPG seasons).

**Conclusion for RQ1:** Minutes per game and shooting efficiency (FG%, FT%, 3P%) are the dominant predictors of scoring. Turnovers are also strongly positive — not because turnovers help, but because high-usage players who score a lot also naturally turn it over more. Defensive statistics (steals, blocks, rebounds) are associated with lower scoring, reflecting positional specialization.

---

### RQ2: Shooting Efficiency by Position Over Time

**Figure 6: Effective Field Goal % (eFG%) by Position Over Time**

![Figure 6](fig6_efg_by_position_over_time.png)

eFG% has risen across all five positions from 1980 to 2022. The metric adjusts for the extra value of 3-pointers, making it the best single measure of shooting efficiency. All positions became meaningfully more efficient over the 40-year window.

---

**Figure 7: 3-Point Shooting % by Position Over Time**

![Figure 7](fig7_3p_by_position_over_time.png)

This chart tells the story of the 3-point revolution by position. In the early 1980s, only guards and small forwards attempted 3-pointers with any regularity. By 2022, **centers** — traditionally interior players — are averaging over 30% from three. This reflects the rise of the "stretch big," a position that did not meaningfully exist 30 years ago.

---

**Figure 8: Shooting Efficiency by Position and Era**

![Figure 8](fig8_efg_boxplot_era.png)

Comparing efficiency across four eras (1980s, 1990s, 2000s, 2010s–2022), every position improved in every decade. The gap between the highest and lowest efficiency positions has also narrowed — the modern NBA demands shooting from all five spots on the floor.

**Conclusion for RQ2:** Shooting efficiency has risen steadily across all positions over the past four decades. The most dramatic change is among centers, whose 3-point shooting went from essentially nonexistent to a core part of their offensive game. This reflects a broader structural shift in how the NBA is played — spacing, ball movement, and three-point shooting are now universal priorities regardless of position.

---

## Key Takeaways

- **Scoring is driven primarily by opportunity (minutes) and efficiency (FG%, FT%, 3P%).** The regression model explains 84.4% of variation in PPG with just nine statistics.
- **High-usage players turn it over more, but score far more too** — turnovers are a side effect of being a primary offensive option, not a drag on scoring.
- **The NBA has undergone a fundamental positional shift.** Centers who could not shoot from the perimeter in 1985 are now expected to. Every position has become more versatile and more efficient over time.
- **Defensive specialists sacrifice scoring.** Players with high blocks, steals, and rebounds tend to score less — reflecting the trade-off between offensive and defensive roles.

---

## Files in This Repository

| File | Description |
|---|---|
| `nba_analysis.R` | Full R code for data cleaning, EDA, regression, and visualizations |
| `NBA Player Stats(1950 - 2022).csv` | Raw dataset from Kaggle |
| `fig1_pts_distribution.png` | Histogram of points per game |
| `fig2_pts_by_position.png` | Average PPG by position |
| `fig3_correlations.png` | Correlation of stats with PPG |
| `fig4_regression_coefficients.png` | Regression coefficient plot |
| `fig5_actual_vs_predicted.png` | Model fit: actual vs predicted PPG |
| `fig6_efg_by_position_over_time.png` | eFG% trends by position (1980–2022) |
| `fig7_3p_by_position_over_time.png` | 3P% trends by position (1980–2022) |
| `fig8_efg_boxplot_era.png` | eFG% by position and era |

---

## How to Reproduce

1. Download `NBA Player Stats(1950 - 2022).csv` from [Kaggle](https://www.kaggle.com/datasets/loganlauton/nba-players-and-team-data)
2. Open `nba_analysis.R` in RStudio
3. Update the file path in the `read_csv()` call to match your local directory
4. Run the full script (Ctrl+A → Ctrl+Enter)
5. All figures will be saved as PNG files in your working directory

**Required R packages:** `tidyverse`, `ggplot2`, `broom`

---

*Data source: Basketball Reference via Kaggle (Logan Lauton). Analysis conducted for ECON 4970, Georgia State University, Spring 2026.*
