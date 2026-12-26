# What Drives High School Graduation in NYC?

Some New York City public high schools graduate everybody. Others graduate half. I wanted to see which things about a school go with a higher graduation rate, and which one matters most.

I joined five NYC Open Data files covering **414 public high schools** and looked at the Class of 2023.

Project for Predictive Analytics and Business Forecasting, MS in Data Science, St. John's University, Fall 2026.

![Attendance against graduation rate](figures/attendance_vs_grad_rate.png)

## What I found

**1. Attendance is the strongest factor.** Schools with attendance 10 points higher graduated about 5 points more students, with everything else held the same. It came out first all three ways I ranked the variables.

**2. Need matters too.** Schools with more economic need, more English learners and more students with disabilities had lower graduation rates.

**3. Eight school characteristics explain about 46% of the differences.** That's a good chunk, but more than half comes from things I didn't have.

**4. The counselor result came out backwards.** Schools with *more* students per counselor graduated slightly more. I don't think that means counselors don't help. Schools with higher need tend to have more counselors for each student, so the number says more about where counselors get sent than what they do.

![Which variables matter most](figures/what_matters_most.png)

## How it works

1. **Join:** five files matched on each school's DBN code.
2. **Clean:** I kept schools with at least 20 students in the class and complete data. Transfer and charter schools are not included.
3. **Explore:** histograms, scatterplots, correlation and a borough comparison.
4. **Model:** linear regression on eight variables, then a GAM to look for curves. The GAM explained 54%.
5. **Rank:** each variable on its own, all of them on the same scale, and what the model loses when one is taken out. I also ran all 255 combinations to see which results hold up.
6. **Check:** I ran it again without the 29 schools where the city only reports economic need as "Above 95%." Attendance still came out strongest.

## What this can't tell you

- It doesn't prove attendance *causes* graduation. Students who are about to drop out also stop showing up.
- It's about schools, not individual students.
- This class went through COVID. Regents exams were canceled in 2020 and 2021, which pushed graduation rates up across the city.
- Class size is from 2018-19, the latest school-level file I could find. Most of the other numbers are from 2021-22.

## What's in here

| Path | What it is |
|---|---|
| `nyc_grad_rates.R` | The full analysis |
| `results.txt` | What the script prints |
| `make_figures.R` | Makes the charts on this page |
| `data/nycGradRates.xlsx` | The joined data, with a data dictionary and sources |

## Run it yourself

Open the folder in R or RStudio:

```r
install.packages(c("readxl", "lmtest", "gam"))
source("nyc_grad_rates.R", echo = TRUE)
source("make_figures.R")
```

## Data sources

All from NYC Open Data, pulled December 7, 2026: [graduation results](https://data.cityofnewyork.us/d/mjm3-8dw8), [demographic snapshot](https://data.cityofnewyork.us/d/c7ru-d68s), [school quality reports](https://data.cityofnewyork.us/d/dnpx-dfnc), [class size](https://data.cityofnewyork.us/d/puec-8mer) and [guidance counselors](https://data.cityofnewyork.us/d/vmdx-uykr).

**Adam Nash** | [github.com/naaash03](https://github.com/naaash03)
