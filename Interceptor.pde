/*
 * Interceptor, Enemy craft
 */

class Interceptor extends Hostile {
  float speed;
  float weaveAmp;
  float weaveSpd;
  float weavePhase;
  int fireClock;
  int fireWait;
  Plane craft;

  /*
   * Dive in from the top of the view.
   *
   * input: combat encounter
   * input: posX   spawn X
   * input: posY   spawn Y
   */
  Interceptor(Encounter combat, float posX, float posY) {
    super(combat, posX, posY, 2, 22);
    speed = random(2.4, 3.6);
    weaveAmp = random(1.4, 2.6);
    weaveSpd = random(0.05, 0.09);
    weavePhase = random(TWO_PI);
    fireWait = (int) random(48, 78);
    fireClock = fireWait;
    craft = new Plane(posX, posY);
    craft.paintHostile();
  }

  /*
   * Weave down the view, bank with the weave, fire when in range.
   */
  void update() {
    if (!live) return;

    posY += speed;
    posX += sin(combat.playTick * weaveSpd + weavePhase) * weaveAmp;
    posX = constrain(posX, 60, width - 60);
    craft.bank = sin(combat.playTick * weaveSpd + weavePhase) * 38;
    hitRad = 20 * (approachScale() / 0.4);

    if (posY > height + 90) {
      live = false;
      return;
    }

    fireClock--;
    if (fireClock <= 0 && posY > 40 && posY < combat.courier.posY - 80) {
      fire();
      fireClock = fireWait;
    }
  }

  /*
   * Aimed shot at the courier.
   */
  void fire() {
    float scrX = screenX();
    float scrY = screenY() + 18;
    float offX = combat.courier.posX - scrX;
    float offY = combat.courier.posY - scrY;
    float mag = dist(0, 0, offX, offY);
    if (mag < 1) return;
    float spd = 6.2;
    combat.addShot(new Shot(scrX, scrY, offX / mag * spd, offY / mag * spd, false, 12));
  }

  /*
   * Draw the hostile Plane, scaled as it "approaches" the camera.
   */
  void display() {
    if (!live) return;
    craft.posX = screenX();
    craft.posY = screenY();
    craft.display(approachScale(), PI);
  }

  /*
   * Grow from 0.22 to 0.55 as the craft travels down the view.
   *
   * @return uniform scale
   */
  float approachScale() {
    return constrain(map(posY, -40, height * 0.85, 0.22, 0.55), 0.22, 0.55);
  }

  /*
   * Ram damage.
   *
   * @return 22
   */
  float ramDamage() {
    return 22;
  }
}
