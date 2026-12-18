library(readxl)
library(dplyr)
library(stringr)
library(tidyr)
library(ggplot2)

extract_low_salary <- function(salary_str) {
  as.numeric(str_extract(salary_str, "^[0-9.]+"))
}

# 函数2：判断该薪资是否为高薪岗位（>= 20K）
is_high_salary <- function(salary_value) {
  ifelse(is.na(salary_value), FALSE, salary_value >= 20)
}

# 3. 读入数据与基础清理
jobs_raw <- read_excel("boss_jobs.xlsx")
jobs_clean <- jobs_raw
jobs_clean <- mutate(jobs_clean, across(where(is.character), str_trim))
jobs_clean <- distinct(jobs_clean)
jobs_clean <- mutate(jobs_clean,
                     salary_type = case_when(
                       str_detect(salary, "K") ~ "月薪",
                       str_detect(salary, "/天") ~ "日薪",
                       TRUE ~ "其他"
                     ),
                     salary_low  = extract_low_salary(salary),
                     salary_high = as.numeric(str_extract(salary, "(?<=-)[0-9.]+(?=K)")),
                     salary_mid_k = if_else(salary_type == "月薪", (salary_low + salary_high) / 2, NA_real_),
                     salary_months = as.numeric(str_extract(salary, "(?<=·)[0-9]+(?=薪)"))
) %>%
  mutate(is_high = is_high_salary(salary_mid_k))
jobs_clean %>%
  count(salary_type) %>%
  knitr::kable(caption = "薪资类型分布")
jobs_clean <- mutate(jobs_clean,
                     exp = case_when(
                       str_detect(requirements, "经验不限") ~ "经验不限",
                       str_detect(requirements, "在校/应届|应届生") ~ "在校/应届",
                       str_detect(requirements, "天/周") ~ "实习",
                       str_detect(requirements, "10年以上") ~ "10年以上",
                       str_detect(requirements, "5-10年") ~ "5-10年",
                       str_detect(requirements, "3-5年") ~ "3-5年",
                       str_detect(requirements, "1-3年") ~ "1-3年",
                       str_detect(requirements, "1年以内") ~ "1年以内",
                       TRUE ~ "其他"
                     ),
                     edu = case_when(
                       str_detect(requirements, "学历不限") ~ "学历不限",
                       str_detect(requirements, "博士") ~ "博士",
                       str_detect(requirements, "硕士") ~ "硕士",
                       str_detect(requirements, "本科") ~ "本科",
                       str_detect(requirements, "大专") ~ "大专",
                       str_detect(requirements, "高中") ~ "高中",
                       str_detect(requirements, "中专/中技") ~ "中专/中技",
                       TRUE ~ "其他"
                     )
)
tags_long <- jobs_clean %>%
  select(company, position, address, tags) %>%
  separate_rows(tags, sep = ",") %>%
  mutate(tags = str_trim(tags)) %>%
  filter(!is.na(tags), tags != "")
#| fig-cap: "岗位数量最多的10个城市"
jobs_clean %>%
  count(address, sort = TRUE) %>%
  slice_head(n = 10) %>%
  ggplot(aes(x = reorder(address, n), y = n)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(x = "城市", y = "岗位数") +
  theme_minimal()
#| fig-cap: "招聘岗位数最多的10家公司"
jobs_clean %>%
  count(company, sort = TRUE) %>%
  slice_head(n = 10) %>%
  ggplot(aes(x = reorder(company, n), y = n)) +
  geom_col(fill = "tomato") +
  coord_flip() +
  labs(x = "公司", y = "岗位数") +
  theme_minimal()
exclude_tags <- c(
  "数据分析师", "数据分析", "数据分析专员", "数据分析岗",
  "数据分析工程师", "数据分析经理", "数据分析主管",
  "数据分析专家", "数据分析员", "数据分析方向",
  "数据分析挖掘", "数据分析管理", "数据分析师助理",
  "商业分析", "商业数据分析", "业务分析", "业务数据分析"
)

tags_skill <- filter(tags_long, !tags %in% exclude_tags)
#| fig-cap: "出现频率最高的15个技能标签"
#| fig.height: 5
skill_top15 <- tags_skill %>% count(tags, sort = TRUE) %>% slice_head(n = 15)

ggplot(skill_top15, aes(x = reorder(tags, n), y = n)) +
  geom_segment(aes(x = tags, xend = tags, y = 0, yend = n), color = "grey70") +
  geom_point(aes(color = n), size = 3.5) +
  scale_color_gradient(low = "lightblue", high = "darkblue") +
  coord_flip() +
  labs(x = "技能", y = "出现次数", color = "出现次数") +
  theme_minimal() +
  theme(legend.position = "none") #隐藏图例
#| fig-cap: "月薪岗位薪资分布（K/月）"
salary_data <- filter(jobs_clean, !is.na(salary_mid_k))

ggplot(salary_data, aes(x = salary_mid_k)) +
  geom_histogram(binwidth = 2, fill = "steelblue", color = "white") +
  labs(x = "月薪中点（K）", y = "岗位数") +
  theme_minimal()
#| fig-cap: "不同经验档位的月薪分布（箱线图）"
#| fig.height: 4.5
exp_data <- filter(jobs_clean, !is.na(salary_mid_k), exp != "其他")
exp_levels <- c("在校/应届", "经验不限", "1年以内", "1-3年", "3-5年", "5-10年", "10年以上")
exp_data <- mutate(exp_data, exp = factor(exp, levels = exp_levels))

ggplot(exp_data, aes(x = exp, y = salary_mid_k, fill = exp)) +
  geom_boxplot(alpha = 0.7, outlier.color = "red", outlier.size = 1) +
  coord_flip() +
  scale_fill_viridis_d(option = "mako", guide = "none") + 
  labs(x = "经验要求", y = "月薪中点（K）") +
  theme_minimal() +
  theme(panel.grid.major.y = element_blank())
#| fig-cap: "不同学历要求的平均月薪"
edu_data <- filter(jobs_clean, !is.na(salary_mid_k), edu != "其他")
edu_summary <- summarise(group_by(edu_data, edu), 平均月薪 = mean(salary_mid_k), 岗位数 = n())
edu_summary <- filter(edu_summary, 岗位数 >= 5)

# 指定顺序
edu_levels <- c("中专/中技", "高中", "学历不限", "大专", "本科", "硕士")
edu_summary <- mutate(edu_summary, edu = factor(edu, levels = edu_levels))

ggplot(edu_summary, aes(x = 平均月薪, y = edu)) +  # 注意这里 x 和 y 的位置换了
  geom_col(fill = "tomato", width = 0.6) +
  labs(y = "学历要求", x = "平均月薪（K）") +
  theme_minimal()
#| fig-cap: "各城市数据分析岗位数量与薪资分布"
#| fig.height: 4.5
# 如果没安装 ggrepel 包，请先在控制台运行 install.packages("ggrepel")
library(ggrepel) 

city_summary <- jobs_clean %>%
  filter(!is.na(salary_mid_k)) %>%
  group_by(address) %>%
  summarise(
    岗位数 = n(),
    平均薪资 = mean(salary_mid_k),
    高薪岗位数 = sum(salary_mid_k >= 20)
  ) %>%
  filter(岗位数 >= 10) 

ggplot(city_summary, aes(x = 岗位数, y = 平均薪资, size = 高薪岗位数, color = address)) +
  geom_point(alpha = 0.7, stroke = 1) +
  geom_text_repel(aes(label = address), size = 3.5, 
                  box.padding = 0.5, point.padding = 0.5, 
                  show.legend = FALSE) +
  scale_size_continuous(range = c(4, 12), name = "20K以上\n高薪岗数量") +
  scale_color_viridis_d(guide = "none") + 
  guides(
    color = "none", 
    size = guide_legend(override.aes = list(color = "grey50", alpha = 0.8))
  ) +
  labs(x = "岗位总数（个）", y = "平均月薪（K）") +
  theme_minimal() +
  theme(legend.position = "right")
reg_data <- filter(jobs_clean, !is.na(salary_mid_k))
reg_data$exp <- factor(reg_data$exp, levels = c("在校/应届", "1年以内", "1-3年", "3-5年", "5-10年", "10年以上", "经验不限"))
reg_data$edu <- factor(reg_data$edu, levels = c("中专/中技", "高中", "大专", "本科", "硕士"))
reg_data$address <- factor(reg_data$address)
reg_data$has_sql <- as.integer(str_detect(reg_data$tags, "SQL"))
reg_data$has_python <- as.integer(str_detect(reg_data$tags, "Python"))
reg_data$has_excel <- as.integer(str_detect(reg_data$tags, "Excel"))
model1 <- lm(salary_mid_k ~ address + exp + edu + has_sql + has_python + has_excel, data = reg_data)
summary(model1)