# makes the charts in the README. run it from the project folder
library(readxl)
gdf <- as.data.frame(read_excel("data/nycGradRates.xlsx", sheet = "nycGrad"))
gdf$studentsPerCounselor <- gdf$enrollment / gdf$counselors
ivs <- c("eni", "attendance", "ellPct", "swdPct", "femalePct",
         "classSize", "studentsPerCounselor", "enrollment")
labs <- c("Economic need", "Attendance", "English learners", "Students w/ disabilities",
          "Female %", "Class size", "Students per counselor", "Enrollment")

png("figures/attendance_vs_grad_rate.png", width = 1600, height = 1000, res = 200)
par(mar = c(4.5, 4.5, 3, 1))
plot(gdf$attendance, gdf$gradRate, pch = 19, col = rgb(0.13, 0.4, 0.67, 0.45),
     main = "Schools with better attendance graduate more students",
     xlab = "Average attendance, 2021-22 (%)", ylab = "4-year graduation rate, Class of 2023 (%)")
abline(lm(gradRate ~ attendance, data = gdf), col = "firebrick", lwd = 2)
dev.off()

zdf <- as.data.frame(scale(gdf[, c("gradRate", ivs)]))
b   <- coef(lm(gradRate ~ ., data = zdf))[-1]
names(b) <- labs
b <- b[order(abs(b))]
png("figures/what_matters_most.png", width = 1600, height = 1000, res = 200)
par(mar = c(4.5, 11, 3, 2))
p <- barplot(b, horiz = TRUE, las = 1, xlim = c(-0.35, 0.5), border = NA,
             col = ifelse(b > 0, "steelblue", "firebrick"),
             main = "Attendance matters most", cex.names = 0.9,
             xlab = "Effect with the other 7 held fixed (standardized)")
abline(v = 0)
text(b, p, sprintf("%.2f", b), pos = ifelse(b > 0, 4, 2), cex = 0.85)
dev.off()
