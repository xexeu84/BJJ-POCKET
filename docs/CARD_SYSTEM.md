# Card System - Collectibles and NFC Validation

## 1. Goal
Reward major achievements with personalized collectible cards while preventing fake results.

## 2. Card Triggers
1. Championship win:
   1. User reports result.
   2. Coach validates result.
   3. If position is 1, a card is minted.
2. Open Mat streak milestone:
   1. Winner reports match with NFC tokens.
   2. Loser confirms result with NFC token.
   3. Match is confirmed.
   4. Winner streak updates.
   5. A card is minted at each 100-win milestone.
3. Limited common packs:
   1. Large verified achievements mint a limited pack of common cards.
   2. Each unit has serial (`unit_no/max_units`) and cannot be duplicated beyond cap.

## 3. Rarity Rules
1. Championship cards:
   1. Rarity is derived from championship tier and importance score.
   2. World/very high importance can mint mythic cards.
2. Open Mat streak cards:
   1. 100 wins: epic baseline.
   2. Higher milestones can escalate rarity.
3. Common pack cards:
   1. Always common.
   2. Limited units per achievement anchor.

## 4. Anti-Cheat
1. Match result is never final without loser confirmation.
2. NFC tokens are hashed server-side.
3. Pending duplicate winner-loser reports in the same session are blocked.
4. Streak logic only runs on confirmed matches.
5. Winner/loser can attach collectible cards as extra confirmation medium.
6. Championship rare-card transfer only occurs after teacher verification.

## 5. Core Tables
1. `collectible_cards`
2. `championships`
3. `user_championship_results`
4. `open_mat_matches`
5. `user_open_mat_streaks`
6. `championship_matches`
7. `card_transfer_events`

## 6. Core Functions
1. `submit_open_mat_match_result(...)`
2. `confirm_open_mat_match_result(...)`
3. `submit_championship_result(...)`
4. `verify_championship_result(...)`
5. `mint_collectible_card(...)`
6. `mint_limited_common_cards_for_user(...)`
7. `submit_championship_match(...)`
8. `verify_championship_match(...)`
9. `transfer_championship_rare_card(...)`
10. `burn_one_championship_rare_card(...)`

## 7. Transfer and Loss Rules
1. Championship cards are minted as transferable rare+ assets.
2. On verified championship defeat, one rare championship card is auto-transferred from loser to winner.
3. Federation/association ranking updates can trigger automatic burn of one championship rare card when status/rank downgrade is detected.

## 8. Crowdfunding Exchange Rules
1. Campanas de crowdfunding pueden listar cartas transferibles como recompensa.
2. El aporte puede ser:
   1. `altruistic_donation`: donacion sin recompensa.
   2. `card_purchase`: compra de carta coleccionable listada por el atleta.
3. En compra de carta, la transferencia del activo se ejecuta en la misma transaccion del aporte confirmado.
