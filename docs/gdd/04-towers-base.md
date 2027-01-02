# 04 Towers and Base

## Tower
- Static. Has HP, damage, range, cooldown.
- Targets the closest enemy unit in range. Minions first (starting rule, tunable). Heroes join the list in M2.
- Inner tower is protected: it cannot be attacked until the outer tower is destroyed.

## Base
- Static. Has HP. Does not attack in M1.
- Cannot be attacked until both towers of that team are destroyed.
- Base HP at 0 ends the match.

## Acceptance criteria
- Given a tower and an enemy minion in range, When the tower cooldown ends, Then the minion loses `tower.attack_damage` HP.
- Given a tower and enemies out of range, When the sim ticks, Then the tower does not attack.
- Given a team with the outer tower alive, When an enemy attacks the inner tower, Then the attack is rejected and HP does not change.
- Given a team with a tower alive, When an enemy attacks the base, Then the attack is rejected.
- Given a team with both towers destroyed, When an enemy attacks the base, Then the base loses HP.
- Given a base at 0 HP, When the win check runs, Then the match ends and the other team wins.

## Tower warning view (T32)
- The ring shows the tower attack range on the ground. It is yellow, and red while the tower is shooting the hero.
- A tower shot draws a bullet from the top of the tower to the target. The bullet is a picture only. Damage comes from the sim.

### Acceptance criteria
- Given an enemy tower and the human hero within the tower range plus 6 units, When the match draws, Then the tower shows its range ring in yellow.
- Given the hero is farther than that, or dead, or the tower is on the hero's team, Then no ring shows.
- Given the tower's last target is the hero and the hero is in range, When the match draws, Then the ring is red.
- Given the tower shot something else, or the hero left the range, Then the ring is yellow.
- Given a tower shoots, When the shot happens, Then one bullet flies from the tower to the target and is removed on arrival.
