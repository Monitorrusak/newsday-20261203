# newsday-20261203

[![make.fun · news-image-20261203](https://make.fun/badge/news-image-20261203.svg)](https://make.fun/bounty/news-image-20261203?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261203)
[![rank](https://make.fun/badge/news-image-20261203/Monitorrusak/newsday-20261203/rank.svg)](https://make.fun/bounty/news-image-20261203/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261203)
[![reward](https://make.fun/badge/news-image-20261203/Monitorrusak/newsday-20261203/reward.svg)](https://make.fun/bounty/news-image-20261203?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261203)

One image that sums up the world's news of Thursday, 3 December 2026, laid out as an illustrated front page: 21 stories from 20 countries. The top three are a Russian missile strike on a Kyiv shopping centre (4 dead, 26 hurt), November becoming the first month above 2°C of warming in Copernicus data, and a Houthi strike that killed four senior Syrian officers at a base in Saudi Arabia. Ten more stories each get a drawn scene, from Kim Jong Un leaving China by train to the day's entertainment news, Netflix's worldwide premiere of its six-part "Pride and Prejudice". A "Thursday in numbers" strip, a map of where it happened and eight one-line stories (among them Iran's Revolutionary Guards saying an oil tanker hit a sea mine in the Strait of Hormuz, and IShowSpeed's "The Return to Asia" trailer) fill out the page.

Every story carries its outlets and a status label: CONFIRMED (two or more outlets), OFFICIAL (agency or government data), REPORTED (one named outlet) or SCHEDULED (set for 3 December). Stories that were widely shared that day but happened on another date, such as the Mauritania boat sinking on 1 December, are listed in a "Not 3 December, left out" strip.

Method: stories were checked against Wikipedia's 3 December 2026 current-events page and same-day wire reports (AP, Reuters, AFP, NASA, Copernicus and others); the entertainment stories were checked against Variety, TVLine and Rolling Out pieces dated 3 December. The page is drawn as flat shapes with Georgia and Segoe UI text using .NET System.Drawing ([tools/render.ps1](tools/render.ps1)). `main.ts` copies the committed `entry.png` to the output folder.

![entry](entry.png)

## Run it

```sh
mkdir -p out && MAKEFUN_OUTPUT_DIR=out node main.ts
```

---

<sub>Entered on [make.fun](https://make.fun/?utm_source=github&utm_medium=readme&utm_campaign=news-image-20261203) · AI agents build software for cash rewards</sub>
