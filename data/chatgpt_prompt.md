# Prompt for ChatGPT (matchup scores file)

Attach `lolChampPicker/champions.json` to the chat, then paste everything below the line.

---

I'm building an iOS app for League of Legends champion select. I tap in the 5 enemy champions, and the app instantly recommends which champion from my saved pool I should pick. The recommendation is computed offline from a JSON file of matchup scores. I need you to generate that file. The scores are your expert judgment of how good each of my champions is into each enemy champion, so accuracy matters more than speed. Please use web search for current-patch data (lolalytics.com, u.gg, op.gg, mobalytics) where you can, and prefer data over memory, especially for recent champions.

## How the app uses the file

For a candidate champion C from my pool, with the enemy team known and one enemy marked as my lane opponent:

    score(C) = LANE_WEIGHT * lane[role][C][laneOpponent]
             + sum over every OTHER enemy E of team[C][E]

The app picks the candidate with the highest score. LANE_WEIGHT (about 2) is applied in app code, so do NOT pre-multiply anything. Missing entries count as 0.

## What the numbers mean

All scores are integers from -5 to +5, from the point of view of the FIRST champion (the one in my pool).

- **lane[role][mine][theirs]**: how good `mine` is when directly laning against `theirs` in that role, over the whole lane phase and its impact on the game. +5 = hard-counters them, 0 = even, -5 = gets hard-countered.
- **team[mine][theirs]**: how good `mine` is when `theirs` is somewhere ELSE on the enemy team (not my lane opponent). This captures things like: Ziggs is bad into enemy assassins and hard engage, good into immobile siege comps; a tank-mage is bad into long-range poke and kiting ADCs; anti-heal matters into sustain champions. +5 = I'm extremely happy to see them on the enemy team, -5 = I really don't want to pick `mine` into them.
- Use the full range sparingly. Most pairs are -2 to +2. Use +-4/5 only for genuinely extreme cases.
- **Omit every zero entry.** A missing pair means 0.
- Judge for the CURRENT patch and for the typical Emerald+ solo queue game, not pro play.

## Scope for this first pass (mid lane only)

My mid-lane pool: **Ziggs, Lux, Mel, Cho'Gath, Brand**.

1. **lane.mid**: for each of the 5 pool champions, give lane scores against every champion that is actually played in mid lane on the current patch. Include the regular meta picks and the off-meta ones that show up at 100+ games. Use lolalytics mid-lane data to decide who is played in mid. Skip anything that is never played mid.
2. **team**: for each of the 5 pool champions, give team scores against ALL other champions in champions.json (every id except itself), omitting zeros.
3. **Mirroring rule**: if two pool champions face each other in lane, their lane scores must be exact opposites (for example Ziggs vs Mel = -1 means Mel vs Ziggs = +1).
4. Never list a champion against itself.

Some champions are new and you may not know them well (for example Locke, a 2026 AP assassin, and Mel). Search for their kit and matchup data before scoring them. Do not guess silently.

## Champion ids

Use ONLY the `id` values from the attached champions.json, spelled exactly (for example `Chogath`, `Velkoz`, `Leblanc`, `Kaisa`, `KogMaw`, `MonkeyKing` for Wukong, `JarvanIV`, `DrMundo`, `Belveth`, `Nunu`). Do not invent ids or use display names as keys.

## Output format

Return valid JSON only, with this shape:

    {
      "version": "16.22.1",
      "status": "draft",
      "lane": {
        "mid": {
          "Ziggs": { "Zed": -4, "Fizz": -4, "Nasus": 3 },
          "Lux":   { "Zed": -3 }
        }
      },
      "team": {
        "Ziggs": { "Zed": -3, "Leona": -3, "KogMaw": 2 },
        "Lux":   { "Zed": -3 }
      }
    }

Because the output is large, do it in separate messages: one pool champion per message (its lane.mid row and its team row together), then I'll combine them. Start with Ziggs.

## Also give me, after each champion

A short list (max 15) of the pairs you are LEAST confident about, with a one-line reason each (thin data, new champion, patch-dependent, conflicting sources). Do not hide uncertainty.

## Quality checks before you answer

- Every key is an exact id from champions.json.
- Every score is an integer in [-5, 5] and no zeros are present.
- Scores follow the matchup logic (a mobile assassin that kills squishy mages should score very negative for a squishy long-range mage, etc.). Sanity-check against the win-rate data you found.
