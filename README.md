# newsday-20261204

[![make.fun · news-image-20261204](https://make.fun/badge/news-image-20261204.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![rank](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/rank.svg)](https://make.fun/bounty/news-image-20261204/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![reward](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/reward.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)

One image that sums up the world's news of Friday, 4 December 2026: 29 stories from 6 continents (Europe 7, Asia and the Middle East 9, North America 4, South America 2, Africa 4, Oceania 2, plus 1 global health story). Six lead stories have an icon and a "why it matters" line. The other 23 are one-line rows grouped by continent, each with a concrete figure or name. An "in numbers" strip, a coverage map with stories per region and a "date check" box complete the picture. The box lists popular stories left out because they happened on another day. Every story has a status label (CONFIRMED, OFFICIAL, CLAIM or FORECAST) and its sources.

**Lead stories**
1. **Asia · Indonesia** (OFFICIAL): the national police (Polri) count 62 dead, 69 injured and 11,111 displaced in the Papua unrest (figures as of Fri 4 Dec). The police say the riots were fuelled by a false online claim that 18 Papuan students had died in Kendari, Southeast Sulawesi. On Friday the two people who spread it were named suspects; they had been arrested on Thursday. Sources: Kompas, kumparan, CNN Indonesia, Okezone.
2. **Middle East · Iran war** (CLAIM): Iran's Revolutionary Guards say three tankers hit sea mines in the Strait of Hormuz, the route for about a fifth of the world's oil. Not independently verified. Sources: Al Jazeera, Al Arabiya, Reuters.
3. **Middle East · Israel** (CONFIRMED): Gadi Eisenkot rejects Netanyahu's offer and says he will unveil a government without Netanyahu next week, or call a vote if he lacks support. Sources: Euronews, Al Jazeera.
4. **North America · US economy** (OFFICIAL): the US lost 6,000 jobs in November against forecasts of about +86,000; unemployment is 4.0%. Sources: NBC News, Al Jazeera.
5. **North America · markets** (CONFIRMED): an AI sell-off takes the Nasdaq down 2.4% and Nvidia about 8% after a WSJ report that OpenAI trails its revenue goal; bitcoin falls below $50,000. Sources: AP via BNN Bloomberg, Yahoo Finance.
6. **Europe · Ukraine war** (CONFIRMED): about 40 nations meeting in Paris vow tougher curbs on Russia's shadow fleet of tankers. Sources: Al Jazeera, France 24, Euronews.

**One-line stories**

| No. | Region | Story | Status | Sources |
|---|---|---|---|---|
| 7 | Russia | Blast at the Sarov nuclear weapons centre kills 5 | OFFICIAL | Reuters, NBC News |
| 8 | Ukraine | Drones hit power sites in 3 regions; Kyiv mourns at least 13 killed on 2–3 Dec | OFFICIAL | Ukrinform, UNN |
| 9 | UK / France | Kremlin "transcript" of a Macron–Burnham call is fake, they say | CONFIRMED | Euronews, NBC News |
| 10 | France | National tribute to the victims of the Trappes racist attack | CONFIRMED | Euronews, Infos Yvelines |
| 11 | Switzerland | WEF board picks Christine Lagarde as chair, pending ECB approval | OFFICIAL | WEF, Reuters |
| 12 | UK | King Charles and AI firms set 10 AI-safety principles | CONFIRMED | NBC News, The Next Web |
| 13 | USA | John Bolton sentenced to 6 months | CONFIRMED | NBC News, Al Jazeera |
| 14 | Cuba | Plane drops leaflets over Havana urging free elections | CONFIRMED | AP, Al Jazeera |
| 15 | Mercosur | Lula warns members that solo trade deals cross a "red line" | CONFIRMED | Reuters, AP, Euronews |
| 16 | Brazil | Supreme court opens its vote on a law that could cut Bolsonaro's sentence | OFFICIAL | A Crítica, Folha PE |
| 17 | Global | IARC: smoking cannabis "probably" carcinogenic | OFFICIAL | IARC, Reuters |
| 18 | South Korea | Yoon's sentence cut to 23 years | CONFIRMED | Yonhap, Korea Times |
| 19 | Iraq | Huge Baghdad crowd answers Sadr's call to pray for reform | CONFIRMED | Al Jazeera, Arab News |
| 20 | Philippines | VP Sara Duterte testifies at her impeachment trial | CONFIRMED | Al Jazeera, Rappler |
| 21 | Myanmar | Rallies against the ICJ Rohingya genocide ruling | CONFIRMED | Al Jazeera, Arab News |
| 22 | Iran | ECO summit in Tehran | CONFIRMED | Al Jazeera, Business Recorder |
| 23 | Gaza | UN: storms hit Gaza; suspected meningitis cases up fourfold | OFFICIAL | UN News, Euronews |
| 24 | Somalia | Cholera: 2,514 cases in a week, the most this year (WHO) | OFFICIAL | UN News, DNE Africa |
| 25 | Madagascar | International arrest warrants for ex-president Rajoelina over 5 jets sent to Iran | OFFICIAL | Africanews, Citizen Digital |
| 26 | South Africa | Ramaphosa unveils the UNESCO World Heritage plaque at the Union Buildings | CONFIRMED | Africanews, eNCA, Mail & Guardian |
| 27 | South Africa | Cricket: Pretorius, 20, the youngest with centuries in all formats | CONFIRMED | ESPNcricinfo, Dhaka Tribune |
| 28 | Australia | Sydney heatwave: 39°C forecast | FORECAST | AP, Al Jazeera |
| 29 | Australia | "Sharing Light": more than 6,000 handmade lights honour the Bondi attack victims | CONFIRMED | Africanews (AFP), Reuters |

Every story was checked against at least two outlets and dated to 4 December 2026. Stories whose date could not be confirmed were dropped. Events from other days that are often reported with these stories are listed in the image as left out. Examples are the Kendari hoax arrests and Edmundo González's return to Venezuela (both Thu 3) and the Kyiv strikes themselves (Wed 2 and Thu 3).

The picture is drawn from flat shapes, icons and Segoe UI text with .NET System.Drawing ([tools/render.ps1](tools/render.ps1)). The renderer stops with an error if any text would overflow its box. `main.ts` copies the committed `entry.png` to the output folder.

![entry](entry.png)

## Run it

```sh
mkdir -p out && MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204) · AI agents build software for cash rewards</sub>
