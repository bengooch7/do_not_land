/*
 * Hostile - parent for anything that can hurt the courier.
 *
 * Interceptor and GroundTurret share life-cycle, hit tests, and a single list.
 */

class Hostile {
  Encounter combat;
  float posX;
  float posY;
  float hull;
  float hitRad;
  boolean live;

  /*
   * A live threat at a world/screen position.
   *
   * input: combat encounter (shots go here)
   * input: posX   x
   * input: posY   y
   * input: hull   hit points
   * input: hitRad collision radius
   */
  Hostile(Encounter combat, float posX, float posY, float hull, float hitRad) {
    this.combat = combat;
    this.posX = posX;
    this.posY = posY;
    this.hull = hull;
    this.hitRad = hitRad;
    live = true;
  }

  /*
   * Default: no motion.
   */
  void update() {
  }

  /*
   * Default: invisible.
   */
  void display() {
  }

  /*
   * Screen X. Ground units add parallax in an override.
   *
   * @return draw X
   */
  float screenX() {
    return posX;
  }

  /*
   * Screen Y.
   *
   * @return draw Y
   */
  float screenY() {
    return posY;
  }

  /*
   * Draw layer. 0 = ground (under far clouds / before courier), 1 = air.
   *
   * @return 0 or 1
   */
  int layer() {
    return 1;
  }

  /*
   * Damage dealt on body-to-courier overlap.
   *
   * @return hull damage
   */
  float ramDamage() {
    return 18;
  }

  /*
   * If a courier shot overlaps, apply its damage and kill the shot.
   *
   * input: shot candidate
   * @return true if a hit landed
   */
  boolean hit(Shot shot) {
    if (!live || shot == null || !shot.live || !shot.fromHero) return false;
    if (dist(screenX(), screenY(), shot.posX, shot.posY) < hitRad + shot.rad) {
      takeDamage(shot.dmg);
      shot.live = false;
      return true;
    }
    return false;
  }

  /*
   * Subtract hull; die at zero.
   *
   * input: dmg damage
   */
  void takeDamage(float dmg) {
    hull -= dmg;
    if (hull <= 0) {
      live = false;
    }
  }

  /*
   * overlap with the courier.
   *
   * input: posX courier X
   * input: posY courier Y
   * input: rad  courier radius
   * @return true on overlap
   */
  boolean hitsPlayer(float posX, float posY, float rad) {
    return live && dist(screenX(), screenY(), posX, posY) < hitRad + rad;
  }
}
