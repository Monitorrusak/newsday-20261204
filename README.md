# newsday-20261204

[![make.fun · news-image-20261204](https://make.fun/badge/news-image-20261204.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![rank](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/rank.svg)](https://make.fun/bounty/news-image-20261204/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![reward](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/reward.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)

One image that sums up the world's news of Friday, 4 December 2026: 19 stories from 5 continents. Four lead stories each carry a "why it matters" line. Below them are nine shorter panels, six one-line briefs, a map with numbered pins and an "in numbers" strip. A "date check" box lists popular stories left out because they happened on another day. Every story has a status label (CONFIRMED, OFFICIAL, CLAIM or FORECAST) and its sources.

**Lead stories**
1. **Middle East · Iran war** (CLAIM): Iran's Revolutionary Guards say three tankers hit sea mines in the Strait of Hormuz. Sources: Al Jazeera, Al Arabiya, Reuters. Not independently verified.
2. **Indonesia** (OFFICIAL): the national police count 62 dead, 69 injured and 11,111 displaced in the Papua unrest, 39 of the dead in Wamena. Figures as of Fri 4 Dec, 13:50 WIT. Sources: CNN Indonesia, Republika, CNBC Indonesia, AP.
3. **USA** (OFFICIAL): the US economy lost 6,000 jobs in November against forecasts of about +86,000, and unemployment is 4.0%. Sources: NBC News, Al Jazeera.
4. **Europe · Ukraine war** (CONFIRMED): about 40 nations meeting in Paris vow a tougher clampdown on Russia's shadow fleet. Sources: Al Jazeera, France 24, Euronews.

**Shorter panels and briefs**

| No. | Story | Status | Sources |
|---|---|---|---|
| 5 | Sarov nuclear centre blast kills 5 | OFFICIAL | Reuters, NBC News |
| 6 | Leaflets dropped over Havana | CONFIRMED | AP, Al Jazeera |
| 7 | IARC: smoking cannabis "probably" carcinogenic | OFFICIAL | IARC, Reuters |
| 8 | John Bolton sentenced to 6 months | CONFIRMED | NBC News, Al Jazeera |
| 9 | Yoon's sentence cut to 23 years | CONFIRMED | Yonhap, Korea Times |
| 10 | Sadr prayer for reform in Baghdad | CONFIRMED | Al Jazeera, Arab News, The National |
| 11 | Sara Duterte at her impeachment trial | CONFIRMED | Al Jazeera, Rappler |
| 12 | King Charles and AI firms' principles | CONFIRMED | NBC News, The Next Web |
| 13 | Sydney heatwave | FORECAST | AP, Al Jazeera |
| 14 | Abby Choi murder verdict | CONFIRMED | Al Jazeera, NBC News |
| 15 | Myanmar rallies against ICJ ruling | CONFIRMED | Al Jazeera, Arab News |
| 16 | ECO summit in Tehran | CONFIRMED | Al Jazeera, Business Recorder |
| 17 | Kennedy Center closure allowed | CONFIRMED | NBC News, Al Jazeera |
| 18 | Pretorius's century record in Gqeberha | CONFIRMED | ESPNcricinfo, Dhaka Tribune |
| 19 | UN chief on Gaza storms and aid | OFFICIAL | Euronews, Al Jazeera |

Every story was checked against at least two outlets and dated to 4 December 2026. The picture is drawn from flat shapes and Segoe UI text with .NET System.Drawing ([tools/render.ps1](tools/render.ps1)). The renderer stops with an error if any text would overflow its box. `main.ts` copies the committed `entry.png` to the output folder.

![entry](entry.png)

## Run it

```sh
mkdir -p out && MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204) · AI agents build software for cash rewards</sub>
