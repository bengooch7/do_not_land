/*
 * Shot - projectile. Not part of the Hostile hierarchy.
 */

class Shot {
  float posX;
  float posY;
  float velX;
  float velY;
  float rad;
  float dmg;
  boolean live;
  boolean fromHero;

  /*
   * A live bolt.
   *
   * input: posX     start X
   * input: posY     start Y
   * input: velX     velocity X
   * input: velY     velocity Y
   * input: fromHero true if courier-fired
   * input: dmg      hull damage
   */
  Shot(float posX, float posY, float velX, float velY, boolean fromHero, float dmg) {
    this.posX = posX;
    this.posY = posY;
    this.velX = velX;
    this.velY = velY;
    this.fromHero = fromHero;
    this.dmg = dmg;
    rad = fromHero ? 4 : 5;
    live = true;
  }

  /*
   * Integrate; die off-screen.
   */
  void update() {
    if (!live) return;
    posX += velX;
    posY += velY;
    if (posX < -30 || posX > width + 30 || posY < -30 || posY > height + 30) {
      live = false;
    }
  }

  /*
   * Yellow courier bolt or orange hostile bolt.
   */
  void display() {
    if (!live) return;
    pushStyle();
    noStroke();
    if (fromHero) {
      fill(255, 230, 90);
      ellipse(posX, posY, rad * 2, rad * 2.6);
    } else {
      fill(255, 90, 50);
      ellipse(posX, posY, rad * 2.2, rad * 2.2);
    }
    popStyle();
  }
}
