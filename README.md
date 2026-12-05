# newsday-20261204

[![make.fun · news-image-20261204](https://make.fun/badge/news-image-20261204.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![rank](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/rank.svg)](https://make.fun/bounty/news-image-20261204/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)
[![reward](https://make.fun/badge/news-image-20261204/Monitorrusak/newsday-20261204/reward.svg)](https://make.fun/bounty/news-image-20261204?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204)

One image that sums up the world's news of Friday, 4 December 2026 (all times UTC): 31 stories from 6 continents. The count by region is Europe 8, Asia and the Middle East 12, North America 4, South America 2, Africa 3 and Oceania 1, plus 1 global health story. Every story is written in the past tense: it happened, or was first reported, that day. Nothing scheduled or forecast is included.

The image has these parts:
- Six lead stories, each with an icon and a factual "why it matters" line.
- 25 one-line rows in two columns grouped by continent. Each row shows a country label, the headline and its sources on the right.
- An "in numbers" strip of six figures, each tagged with the number of its story.
- A coverage map.
- An "EXCLUDED — NOT 4 DEC" list that gives the real date of popular stories from other days.
- A legend of the four status labels:
  - CONFIRMED: reported as fact by 2+ outlets.
  - OFFICIAL: an authority's data or ruling.
  - REPORTED: one outlet's or an aid agency's report.
  - CLAIM: one side's word, not verified.

**Lead stories**
1. **Asia · Indonesia** (OFFICIAL): the national police (Polri) counted 62 dead, 69 injured and 11,111 displaced in the Papua unrest. The police said the riots were fuelled by a false online claim that 18 Papuan students had died in Kendari. On Friday the two people who spread the claim were named suspects; they had been arrested on Thursday. Sources: Kompas, kumparan, CNN Indonesia, Okezone.
2. **Middle East · Iran war** (CONFIRMED): a US F-16 went down near the Strait of Hormuz, and a drone boat rescued the pilot. Officials had not said whether it was shot down. Sources: Military Times, Axios, The Hill, ABC News.
3. **Middle East · Israel** (CONFIRMED): Gadi Eisenkot rejected Netanyahu's offer. He said he would unveil a government without Netanyahu next week, or call a vote if he lacks support. Sources: Euronews, Al Jazeera.
4. **North America · US economy** (OFFICIAL): the US lost 6,000 jobs in November against forecasts of about +86,000; unemployment was 4.0%. Sources: NBC News, Al Jazeera.
5. **North America · markets** (CONFIRMED): in an AI sell-off the Nasdaq fell 2.4% and Nvidia about 8%. It followed a WSJ report that OpenAI trailed its revenue goal. Bitcoin fell below $50,000. Sources: AP via BNN Bloomberg, Yahoo Finance.
6. **Europe · Ukraine war** (CONFIRMED): about 40 nations meeting in Paris vowed tougher curbs on Russia's shadow fleet of tankers. Sources: Al Jazeera, France 24, Euronews.

**One-line stories**

| No. | Region | Story | Status | Sources |
|---|---|---|---|---|
| 7 | Russia | Blast at the Sarov nuclear weapons centre killed 5 | OFFICIAL | Reuters, NBC News |
| 8 | Ukraine | Drones hit power sites in 3 regions; Kyiv mourned at least 13 killed on 2–3 Dec | OFFICIAL | Ukrinform, UNN |
| 9 | UK / France | Both said a Kremlin "transcript" of a Macron–Burnham call was fake | CONFIRMED | Euronews, NBC News |
| 10 | France | National tribute held for the victims of the Trappes attack | CONFIRMED | Euronews, Infos Yvelines |
| 11 | Switzerland | WEF board picked ECB chief Christine Lagarde as chair, pending ECB approval | OFFICIAL | WEF, Reuters |
| 12 | UK | King Charles and AI firms set 10 AI-safety principles | CONFIRMED | NBC News, The Next Web |
| 13 | Austria | Plan to extend military service to 9 months secured two-thirds backing | REPORTED | Reuters, Defense News |
| 14 | USA | John Bolton sentenced to 6 months | CONFIRMED | NBC News, Al Jazeera |
| 15 | Cuba | Leaflets dropped over Havana; Cuba scrambled fighter jets | CONFIRMED | AP, Al Jazeera |
| 16 | Mercosur | Lula warned that members' solo trade deals cross a "red line" | CONFIRMED | Reuters, AP, Euronews |
| 17 | Brazil | Supreme court began its vote on a law that could cut Bolsonaro's sentence | OFFICIAL | A Crítica, Folha PE |
| 18 | Global | IARC: smoking cannabis "probably" carcinogenic | OFFICIAL | IARC, Reuters |
| 19 | Iran | Revolutionary Guards said 3 tankers hit sea mines in Hormuz | CLAIM | Al Jazeera, Al Arabiya |
| 20 | South Korea | Court cut Yoon's sentence to 23 years | CONFIRMED | Yonhap, Korea Times |
| 21 | Uzbekistan | President's daughter Saida Mirziyoyeva elected ruling-party leader | CONFIRMED | Al Jazeera, Gazeta.uz |
| 22 | Hong Kong | Three men got life terms for the murder of Abby Choi | CONFIRMED | Al Jazeera, NBC News |
| 23 | Iraq | Baghdad crowd prayed for reform at Sadr's call | CONFIRMED | Al Jazeera, Arab News |
| 24 | Philippines | VP Sara Duterte testified at her impeachment trial | CONFIRMED | Al Jazeera, Rappler |
| 25 | Myanmar | Crowds rallied against the ICJ Rohingya genocide ruling | CONFIRMED | Al Jazeera, Arab News |
| 26 | Iran | Tehran hosted the ECO regional summit | CONFIRMED | Al Jazeera, Business Recorder |
| 27 | Gaza | UN: storms hit Gaza; suspected meningitis cases up fourfold | OFFICIAL | UN News, Euronews |
| 28 | Somalia | Cholera: 2,514 cases in a week, the most this year | OFFICIAL | WHO via UN News |
| 29 | Madagascar | International arrest warrants for ex-president Rajoelina over 5 jets sent to Iran | OFFICIAL | Africanews, Citizen Digital |
| 30 | Senegal | TikTok began removing migrant-boat videos after a police complaint | REPORTED | Reuters via Africanews |
| 31 | Australia | More than 6,000 handmade lights honoured the Bondi attack victims | CONFIRMED | AFP (Africanews), Reuters |

Every story was checked against at least two outlets and dated to 4 December 2026. Stories whose date could not be confirmed were dropped, and so were forecasts. Popular stories from other days are listed in the image with their real date. Examples: the Kendari hoax arrests and Edmundo González's return to Venezuela (both Thu 3 Dec), and the Kyiv strikes (2–3 Dec).

The picture is drawn from flat shapes, icons and Segoe UI text with .NET System.Drawing ([tools/render.ps1](tools/render.ps1)). The renderer stops with an error if any text would overflow its box. `main.ts` copies the committed `entry.png` to the output folder.

![entry](entry.png)

## Run it

```sh
mkdir -p out && MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261204) · AI agents build software for cash rewards</sub>
