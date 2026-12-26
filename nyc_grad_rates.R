########################################################################
# BUA Term Paper
# What Drives High School Graduation? School Characteristics and
# 4-Year Graduation Rates in New York City Public High Schools
#
# Data: NYC Open Data (NYC Public Schools). One row per high school.
#       Cross section, secondary data, n = 414.
# DV:   4-year graduation rate, Cohort 2019 (Class of 2023)
# IVs:  8 school characteristics, mostly from 2021-22 (the cohort's
#       junior year). Class size is 2018-19 (latest school level HS
#       file on Open Data). See the dataDictionary sheet.
#
# Note for the paper: Cohort 2019 went through high school during COVID.
# Most Regents exams were cancelled in 2020 and 2021 and students got
# exemptions, which pushed graduation rates up citywide.
########################################################################

# 1. import data (run this from the project folder)
library(readxl)
nycG <- read_excel("data/nycGradRates.xlsx",
                   sheet = "nycGrad")
if (interactive()) View(nycG)

########################################################################
# 2. Prelims
gdf <- nycG                      # keep a copy
dim(gdf)
names(gdf)
data.class(gdf)                  # tbl is not good
gdf <- as.data.frame(gdf)
data.class(gdf)                  # data.frame is good

# make the variables
gdf$studentsPerCounselor <- gdf$enrollment / gdf$counselors   # counselors + social workers

gdf$myVar <- gdf$gradRate
varName <- "Grad Rate (%)"

# the 8 independent variables, in one place so the loops below can use them
ivs <- c("eni", "attendance", "ellPct", "swdPct", "femalePct",
         "classSize", "studentsPerCounselor", "enrollment")
ivLabels <- c("Economic Need Index (%)", "Attendance (%)", "English Learners (%)",
              "Students w/ Disabilities (%)", "Female (%)", "Avg Class Size",
              "Students per Counselor", "Enrollment")

# grad rate by borough
tapply(gdf$myVar, gdf$borough, mean)
tapply(gdf$myVar, gdf$borough, median)
table(gdf$borough)

########################################################################
# 3. Graphical Analysis
# histograms of all of the variables
par(mfrow = c(3, 3))
hist(gdf$myVar, main = paste("Fig. 1", varName), xlab = "%")
for (i in 1:length(ivs)) {
  hist(gdf[, ivs[i]], main = paste("Fig.", i + 1, ivLabels[i]), xlab = ivLabels[i])
}

# scatterplots of the DV against each IV, r in the subtitle
par(mfrow = c(2, 2))
for (i in 1:length(ivs)) {
  scatter.smooth(gdf[, ivs[i]], gdf$myVar,
                 main = paste("Fig.", i + 9, "Grad Rate v", ivLabels[i]),
                 xlab = ivLabels[i], ylab = varName,
                 sub = paste("r =", round(cor(gdf[, ivs[i]], gdf$myVar), 3)))
}

# boxplot by borough (categorical, so a boxplot not a scatterplot)
par(mfrow = c(1, 1))
boxplot(myVar ~ borough, data = gdf, main = "Fig. 18 Grad Rate by Borough", ylab = varName)

########################################################################
# Analytical Methods
# 1. Descriptive Statistics (Table 1)
mean(gdf$myVar); median(gdf$myVar)
summary(gdf[, c("myVar", ivs)])
# extra summary table from class, skipped if the YRmisc package is not installed
if (requireNamespace("YRmisc", quietly = TRUE)) print(YRmisc::ds.summ(gdf[, c("myVar", ivs)], 2))

# 2. Correlation (Table 2)
round(cor(gdf[, c("myVar", ivs)]), 3)

# 3. Regression (Table 3)
# OLS
fit <- lm(myVar ~ eni + attendance + ellPct + swdPct + femalePct +
            classSize + studentsPerCounselor + enrollment,
          data = gdf, na.action = na.omit)
summary(fit)

library(lmtest)
dwtest(fit)    # Durbin-Watson

pv <- predict(fit)
rv <- resid(fit)
par(mfcol = c(2, 2))
hist(rv, main = "Fig. 19 Residuals")
plot(pv, gdf$myVar, main = "Fig. 20 Act v Pred")
scatter.smooth(pv, gdf$myVar, main = "Fig. 21 Act v Pred")
qqnorm(rv); qqline(rv)

# biggest misses (schools the model is most wrong about)
gdf$pred  <- round(pv, 1)
gdf$resid <- round(rv, 1)
head(gdf[order(gdf$resid), c("schoolName", "myVar", "pred", "resid")], 10)    # did worse than predicted
head(gdf[order(-gdf$resid), c("schoolName", "myVar", "pred", "resid")], 10)   # did better than predicted

# Regression - Advanced - GAM
library(gam)
fitG <- gam(myVar ~ s(eni) + s(attendance) + s(ellPct) + s(swdPct) + s(femalePct) +
              s(classSize) + s(studentsPerCounselor) + s(enrollment),
            data = gdf, na.action = na.omit)
summary(fitG)
pvG <- predict(fitG)
cor(gdf$myVar, pvG)^2     # GAM R2, compare to OLS
par(mfrow = c(3, 3))
plot(fitG)

########################################################################
# 4. Which variable matters most? (swapping the variables around)

# A. one variable at a time: simple regression of grad rate on each IV
oneAtATime <- data.frame(variable = ivs, r = NA, rsq = NA, slope = NA, pValue = NA)
for (i in 1:length(ivs)) {
  f <- lm(gdf$myVar ~ gdf[, ivs[i]])
  oneAtATime$r[i]      <- cor(gdf[, ivs[i]], gdf$myVar)
  oneAtATime$rsq[i]    <- summary(f)$r.squared
  oneAtATime$slope[i]  <- coef(f)[2]
  oneAtATime$pValue[i] <- summary(f)$coefficients[2, 4]
}
oneAtATime[, 2:5] <- round(oneAtATime[, 2:5], 4)
oneAtATime[order(-oneAtATime$rsq), ]

# B. standardized coefficients: every variable rescaled to mean 0, sd 1,
#    so a beta of 0.30 means a 1 sd move in that IV moves grad rate 0.30 sd.
#    this is the fair way to compare % against students against counselors
zdf  <- as.data.frame(scale(gdf[, c("myVar", ivs)]))
fitZ <- lm(myVar ~ ., data = zdf)
beta <- data.frame(variable = ivs, beta = round(coef(fitZ)[-1], 3))
beta <- beta[order(-abs(beta$beta)), ]
beta
par(mfrow = c(1, 1), mar = c(5, 12, 4, 2))
barplot(rev(beta$beta), names.arg = rev(beta$variable), horiz = TRUE, las = 1,
        main = "Fig. 22 Standardized Coefficients", xlab = "beta (sd change in grad rate)")
abline(v = 0)
par(mar = c(5, 4, 4, 2))

# C. drop one: how much R2 do we lose when each variable is taken out
fullR2  <- summary(fit)$r.squared
dropOne <- data.frame(variable = ivs, r2WithoutIt = NA)
for (i in 1:length(ivs)) {
  fDrop <- lm(as.formula(paste("myVar ~", paste(ivs[-i], collapse = " + "))), data = gdf)
  dropOne$r2WithoutIt[i] <- summary(fDrop)$r.squared
}
dropOne$r2Lost <- round(fullR2 - dropOne$r2WithoutIt, 4)
dropOne$r2WithoutIt <- round(dropOne$r2WithoutIt, 4)
dropOne[order(-dropOne$r2Lost), ]

# D. every combination of the 8 variables (255 models)
#    keeps the R2 of each model, and for each variable counts how often it
#    is significant at 5% and how often its sign is positive
allModels <- NULL
stab <- data.frame(variable = ivs, models = 0, sig5 = 0, positive = 0)
for (k in 1:length(ivs)) {
  combos <- combn(ivs, k)
  for (j in 1:ncol(combos)) {
    vars <- combos[, j]
    s <- summary(lm(as.formula(paste("myVar ~", paste(vars, collapse = " + "))), data = gdf))
    allModels <- rbind(allModels, data.frame(nVars = k, vars = paste(vars, collapse = " + "),
                                             rsq = round(s$r.squared, 4),
                                             adjRsq = round(s$adj.r.squared, 4)))
    for (v in vars) {
      row <- which(stab$variable == v)
      stab$models[row]   <- stab$models[row] + 1
      stab$sig5[row]     <- stab$sig5[row] + (s$coefficients[v, 4] < 0.05)
      stab$positive[row] <- stab$positive[row] + (s$coefficients[v, 1] > 0)
    }
  }
}
dim(allModels)
head(allModels[order(-allModels$adjRsq), ], 10)            # best 10 models by adjusted R2
allModels[allModels$nVars == 1, ]                          # best single predictor
aggregate(adjRsq ~ nVars, data = allModels, FUN = max)     # best possible adj R2 for each model size
stab$pctSig <- round(stab$sig5 / stab$models * 100, 1)     # % of models where it is significant
stab$pctPos <- round(stab$positive / stab$models * 100, 1) # 100 or 0 = sign never flips
stab[order(-stab$pctSig), ]

########################################################################
# 5. Robustness: drop the 29 schools whose ENI is top coded ("Above 95%")
fitR <- lm(myVar ~ eni + attendance + ellPct + swdPct + femalePct +
             classSize + studentsPerCounselor + enrollment,
           data = gdf[gdf$eniTopCoded == 0, ], na.action = na.omit)
summary(fitR)

########################################################################
# Appendix I - the dataset
print(gdf[, c("dbn", "schoolName", "borough", "cohortSize", "myVar", ivs)], row.names = FALSE)
