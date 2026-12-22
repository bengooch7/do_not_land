/*
 * Player - courier craft. Plane body plus hull, fire, and i-frames.
 */

class Player extends Plane {
  float hull;
  float maxHull;
  float hitRad;
  int iframeEnd;
  int lastShot;
  int shotWait;

  /*
   * Courier at the default takeoff point.
   */
  Player() {
    super(width / 2.0, height - 80);
    maxHull = 100;
    hitRad = 26;
    shotWait = 9;
    reset();
  }

  /*
   * Restore hull, pose, and fire clock.
   */
  void reset() {
    posX = width / 2.0;
    posY = height - 80;
    bank = 0;
    hull = maxHull;
    iframeEnd = 0;
    lastShot = -999;
    paintCourier();
  }

  /*
   * Chase the pointer.
   */
  void update() {
    chase(mouseX, mouseY);
  }

  /*
   * True while i-frames are blinking the model off.
   *
   * @return hide-this-frame flag
   */
  boolean flashing() {
    return frameCount < iframeEnd && frameCount % 6 < 3;
  }

  /*
   * Spawn a forward shot if the cooldown has elapsed.
   *
   * input: combat  encounter that owns the shot list
   * input: playTick current mission frame
   */
  void fire(Encounter combat, int playTick) {
    if (playTick - lastShot < shotWait) return;
    lastShot = playTick;
    float muzX = posX + bank * 0.35;
    float muzY = posY - 108;
    combat.addShot(new Shot(muzX, muzY, bank * 0.04, -15, true, 1));
  }

  /*
   * Apply hull damage unless i-frames are active.
   *
   * input: amount damage
   */
  void damage(float amount) {
    if (frameCount < iframeEnd) return;
    hull -= amount;
    iframeEnd = frameCount + 28;
    if (hull < 0) hull = 0;
  }
}
