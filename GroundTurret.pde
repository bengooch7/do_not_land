/*
 * GroundTurret - city defense. Scrolls with the ground, tracks, fires slowly.
 */

class GroundTurret extends Hostile {
  World world;
  float aim;
  int fireClock;
  int fireWait;

  /*
   * Sit at a world position (often a rooftop).
   *
   * input: combat encounter object
   * input: world  scenery (parallax + scroll)
   * input: posX   world X
   * input: posY   world Y
   */
  GroundTurret(Encounter combat, World world, float posX, float posY) {
    super(combat, posX, posY, 3, 18);
    this.world = world;
    aim = -HALF_PI;
    fireWait = (int) random(70, 110);
    fireClock = fireWait;
  }

  /*
   * Screen X with ground parallax.
   *
   * return: draw X
   */
  float screenX() {
    return posX + world.parallaxShift(world.groundParallax, 0);
  }

  /*
   * Screen Y is world Y.
   *
   * return: draw Y
   */
  float screenY() {
    return posY;
  }

  /*
   * Ground layer.
   *
   * return: 0
   */
  int layer() {
    return 0;
  }

  /*
   * Follow ground scroll, aim at the courier, fire when in range.
   */
  void update() {
    if (!live) return;

    posY += world.scrollSpd;

    float scrX = screenX();
    float scrY = screenY();
    aim = atan2(combat.courier.posY - scrY, combat.courier.posX - scrX);

    if (posY - 20 > height + 40) {
      live = false;
      return;
    }

    fireClock--;
    if (fireClock <= 0 && scrY > 20 && scrY < combat.courier.posY - 40) {
      fire();
      fireClock = fireWait;
    }
  }

  /*
   * Slow aimed shot along the barrel.
   */
  void fire() {
    float scrX = screenX();
    float scrY = screenY();
    float spd = 5.0;
    combat.addShot(new Shot(
      scrX + cos(aim) * 20,
      scrY + sin(aim) * 20,
      cos(aim) * spd,
      sin(aim) * spd,
      false,
      10
    ));
  }

  /*
   * Pad plus a barrel rotated toward the courier.
   */
  void display() {
    if (!live) return;

    float scrX = screenX();
    float scrY = screenY();

    pushStyle();
    pushMatrix();
    translate(scrX, scrY);
    stroke(20);
    strokeWeight(1.5);
    fill(55, 52, 48);
    ellipse(0, 6, 34, 16);
    fill(70, 68, 62);
    ellipse(0, 0, 26, 26);
    rotate(aim);
    fill(40, 38, 36);
    rectMode(CORNER);
    rect(6, -4, 22, 8, 2);
    fill(90, 40, 36);
    ellipse(0, 0, 12, 12);
    popMatrix();
    popStyle();
  }

  /*
   * Light ram if the courier overlaps the pad.
   *
   * return: 8
   */
  float ramDamage() {
    return 8;
  }
}
