# BOSS 直聘数据分析岗位报告

> 用 R 拆解 2,500+ 条招聘信息：数据分析岗到底值多少钱、需要什么技能？

![R](https://img.shields.io/badge/R-4.6.1-276DC3?logo=r&logoColor=white)
![Quarto](https://img.shields.io/badge/Quarto-PDF-75AADB?logo=quarto&logoColor=white)
![ggplot2](https://img.shields.io/badge/ggplot2-visualization-1F77B4)

## 🔎 项目速览

本项目以和鲸社区公开的 BOSS 直聘数据分析相关岗位招聘数据为样本，围绕三个问题展开：

1. **城市**：经验、学历、技能相近时，不同城市的薪资差多少？
2. **经验与学历**：经验回报是否线性？本科学历还值钱吗？
3. **技能**：Python、SQL、Excel 分别对应怎样的薪资溢价？

使用 **R** 完成从“脏数据”清洗、特征工程、可视化到**多元线性回归**的完整流程，最终清洗得到 **2,572 条有效岗位**、**6,900 条岗位—技能记录**，覆盖 **15 个城市**。

## ⭐ 核心发现

- **城市决定薪资下限**：以北京为基准，在控制经验、学历与技能后，南京、武汉的月薪分别低约 **14.36K**、**15.76K**；上海、深圳低约 **5.41K**、**4.29K**。部分新一线城市呈现“岗位多、溢价低”。
- **经验存在“倒 U 型”拐点**：相对在校/应届，经验溢价从 1–3 年 **+3.27K** 上升至 5–10 年 **+17.29K**，10 年以上回落至 **+14.96K**。
- **学历更像敲门砖**：在控制其他变量后，本科相对最低学历基准的溢价不显著；硕士为 **+7.77K**（p = 0.009）。
- **硬技能才是溢价项**：要求 Python、SQL 的岗位分别存在 **+0.84K**、**+0.70K** 的显著溢价；要求 Excel 的岗位反而低 **1.74K**（p = 0.006），提示“报表流水线”型岗位与核心分析岗的分层。
- **模型解释力**：多元线性回归 **R² = 0.6302**，调整后 R² = 0.6261，F = 154（p < 2.2e-16）。

## 📈 图表一览

| 技能需求 Top 15 | 月薪分布 |
| :---: | :---: |
| ![技能需求 Top 15](assets/skill-frequency.png) | ![月薪分布](assets/salary-distribution.png) |
| **不同经验档位的月薪** | **城市岗位数量与薪资** |
| ![不同经验档位的月薪](assets/experience-boxplot.png) | ![城市岗位数量与薪资](assets/city-salary-bubble.png) |

> 更多图表见 `assets/` 目录与完整报告。

## 🧪 方法

| 阶段 | 做法 |
| --- | --- |
| 数据清洗 | 去除文本首尾空格，用 `distinct()` 删除 11 条重复记录，保留 2,572 条岗位 |
| 薪资解析 | 用 `case_when` + 正则识别“月薪 / 日薪 / 多薪”，提取区间上下限与薪数；仅月薪岗位计算中点 `salary_mid_k` |
| 经验与学历 | 从混合的 `requirements` 字段中用关键词匹配拆出 `exp`、`edu`，按“特殊到一般、年限从长到短”的顺序避免误分类 |
| 技能标签 | 将逗号分隔的 `tags` 用 `separate_rows()` 拆成 6,900 条岗位—技能长表，并剔除岗位名称类标签 |
| 描述性分析 | 用 `ggplot2` 绘制城市 / 公司岗位数、技能频率、薪资分布、经验箱线图、学历均值图与城市气泡图 |
| 多元回归 | 以 `salary_mid_k` 为因变量，控制城市、经验、学历，并加入 SQL / Python / Excel 技能虚拟变量；基准组为北京、在校/应届、中专/中技、无技能要求 |

## 📁 文件说明

| 文件 | 说明 |
| --- | --- |
| 📄 [boss-zhipin-report.pdf](boss-zhipin-report.pdf) | 公开版完整报告（26 页，已移除封面及学号等个人信息） |
| 📝 [boss-zhipin-report.qmd](boss-zhipin-report.qmd) | Quarto 源码，包含数据分析与成文 |
| 💻 [boss-zhipin-analysis.R](boss-zhipin-analysis.R) | R 分析脚本 |
| 📊 [boss_jobs.xlsx](boss_jobs.xlsx) | 原始招聘数据（2,583 行 × 7 字段） |
| 📚 [references.bib](references.bib) | 参考文献 |
| 🖼 [assets/](assets/) | 主要图表 |

> 数据来源：[和鲸社区公开数据集](https://www.heywhale.com/mw/dataset/6a241a92df66fe1f8cc2ed5e/file)。数据版权归原发布方所有。

## 🚀 复现

环境：R 4.6.1、Quarto；R 包：`readxl`、`dplyr`、`stringr`、`tidyr`、`ggplot2`、`ggrepel`、`knitr`。

```bash
quarto render boss-zhipin-report.qmd
```

报告中的分析、图表与回归结果均由数据计算得到，`.R` 脚本与 `.qmd` 源码保持一致。

## 💭 局限与思考

- 样本来自公开招聘信息，薪资取区间中点，不能完全等同于实际到手薪资；部分分类存在样本不均衡。
- 结论更适用于互联网 / 通用商业分析类岗位。样本中 R 语言出现频率较低，但这不等于 R 无用——在制药、生物信息、学术研究等深度统计建模场景，R 仍具价值。
- 回归结果刻画的是控制其他变量后的相关性 / 净效应，不宜直接作因果推断。

## 👤 关于作者

**曾伊** · 中南财经政法大学 应用统计学本科（2024–2028）

- GitHub：[@yiZengdreamer](https://github.com/yiZengdreamer)
- 个人主页：[yiZengdreamer/yiZengdreamer](https://github.com/yiZengdreamer)

---

如果这个项目对你有帮助，欢迎点个 ⭐；也欢迎在 Issue 中交流分析思路。
