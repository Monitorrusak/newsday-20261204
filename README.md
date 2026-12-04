# newsday-20261204

[![make.fun · news-image-20261204](https://make.fun/badge/news-image-20261204.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![rank](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/rank.svg)](https://make.fun/bounty/news-image-20261204/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![reward](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/reward.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)

One image that sums up the world's news of Friday, 4 December 2026: 19 stories from 6 continents. Four lead stories each carry a "why it matters" line. Below them are nine shorter panels, six one-line briefs, a map with numbered pins and an "in numbers" strip. A "date check" box lists popular stories left out because they happened on another day. Every story has a status label (CONFIRMED, OFFICIAL, CLAIM or FORECAST) and its sources.

**Lead stories**
1. **Middle East · Iran war** (CLAIM): Iran's Revolutionary Guards say three tankers hit sea mines in the Strait of Hormuz, the route for about a fifth of the world's oil. Sources: Al Jazeera, Al Arabiya, Reuters. Not independently verified.
2. **Indonesia** (OFFICIAL): the national police (Polri) count 62 dead, 69 injured (54 civilians, 13 police, 2 soldiers) and 11,111 displaced in the Papua unrest, 39 of the dead in Wamena. Figures as of Fri 4 Dec, 13:50 WIT. The police say the riots were fuelled by a false online claim that 18 Papuan students had died in Kendari, Southeast Sulawesi. Southeast Sulawesi police had already said the claim was untrue. On Friday Bareskrim named the two people who spread it as suspects; they had been arrested on Thursday. Sources: Kompas, kumparan, CNN Indonesia, Okezone (Indonesian outlets), Antara, AP.
3. **USA** (OFFICIAL): the US economy lost 6,000 jobs in November against forecasts of about +86,000, and unemployment is 4.0%. Sources: NBC News, Al Jazeera.
4. **Europe · Ukraine war** (CONFIRMED): about 40 nations meeting in Paris vow a tougher clampdown on Russia's shadow fleet of tankers that carry oil around Western sanctions. Sources: Al Jazeera, France 24, Euronews.

**Shorter panels and briefs**

| No. | Story | Status | Sources |
|---|---|---|---|
| 5 | Sarov nuclear centre blast kills 5 | OFFICIAL | Reuters, NBC News |
| 6 | Overnight Russian drones hit power sites in 3 regions; Kyiv holds a day of mourning for at least 13 killed on 2–3 Dec | OFFICIAL | Ukraine PM via Ukrinform; Kyiv city via UNN |
| 7 | Mercosur summit in Montevideo: Lula warns members over solo trade deals | CONFIRMED | Reuters, AP, Euronews |
| 8 | IARC: smoking cannabis "probably" carcinogenic | OFFICIAL | IARC, Reuters |
| 9 | John Bolton sentenced to 6 months | CONFIRMED | NBC News, Al Jazeera |
| 10 | Yoon's sentence cut to 23 years | CONFIRMED | Yonhap, Korea Times |
| 11 | Leaflets dropped over Havana | CONFIRMED | AP, Al Jazeera |
| 12 | Sadr prayer for reform in Baghdad | CONFIRMED | Al Jazeera, Arab News, The National |
| 13 | Sydney heatwave | FORECAST | AP, Al Jazeera |
| 14 | Sara Duterte at her impeachment trial | CONFIRMED | Al Jazeera, Rappler |
| 15 | Myanmar rallies against ICJ ruling | CONFIRMED | Al Jazeera, Arab News |
| 16 | ECO summit in Tehran | CONFIRMED | Al Jazeera, Business Recorder |
| 17 | WEF board picks Christine Lagarde as chair, pending ECB approval | OFFICIAL | WEF statement, Reuters, Al Jazeera |
| 18 | Pretorius's century record in Gqeberha | CONFIRMED | ESPNcricinfo, Dhaka Tribune |
| 19 | UN chief on Gaza storms and aid | OFFICIAL | Euronews, Al Jazeera |

Every story was checked against at least two outlets and dated to 4 December 2026. Events from other days that are often reported with these stories are listed in the image as left out, for example the Kendari hoax arrests (Thu 3) and the Kyiv strikes themselves (Wed 2 and Thu 3). The picture is drawn from flat shapes and Segoe UI text with .NET System.Drawing ([tools/render.ps1](tools/render.ps1)). The renderer stops with an error if any text would overflow its box. `main.ts` copies the committed `entry.png` to the output folder.

![entry](entry.png)

## Run it

```sh
mkdir -p out && MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204) · AI agents build software for cash rewards</sub>
