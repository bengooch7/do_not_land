/*
 * Cloud - one rounded-rect puff. Depth only changes speed and parallax slip.
 */

class Cloud {
  World world;
  boolean above;
  float posX;
  float posY;
  float wid;
  float hgt;
  float grey;
  float alpha;
  float depth;
  float speed;
  int cooldown;
  boolean live;

  float minWid;
  float maxWid;
  float minHgt;
  float maxHgt;
  float cornerRad;
  float minGrey;
  float maxGrey;
  float minAlpha;
  float maxAlpha;
  int minCool;
  int maxCool;

  /*
   * Empty slot that will spawn after a staggered cooldown.
   *
   * input: world owning scenery (speed + parallax)
   * input: above true = in front of the courier
   */
  Cloud(World world, boolean above) {
    this.world = world;
    this.above = above;
    minWid = 80;
    maxWid = 900;
    minHgt = 90;
    maxHgt = 800;
    cornerRad = 25;
    minGrey = 200;
    maxGrey = 255;
    minAlpha = 80;
    maxAlpha = 200;
    minCool = 40;
    maxCool = 160;
    live = false;
    cooldown = (int) random(0, maxCool);
  }

  /*
   * Map altitude to scroll speed.
   *
   * input: depth 0..1 inside the layer
   * input: above true if the near layer
   * @return pixels per frame
   */
  float speedForDepth(float depth, boolean above) {
    if (above) {
      return world.scrollSpd * ((world.scrollSpd * 2.3) + depth * 0.75);
    }
    return world.scrollSpd * ((world.scrollSpd * 1.45) + depth * 0.37);
  }

  /*
   * Fill this slot with a new puff just above the view.
   */
  void respawn() {
    wid = random(minWid, maxWid);
    hgt = random(minHgt, maxHgt);
    posX = random(0, width);
    posY = random(-hgt * 0.5, -80);
    grey = random(minGrey, maxGrey);
    alpha = random(minAlpha, maxAlpha);
    depth = random(0, 1);
    speed = speedForDepth(depth, above);
    live = true;
    cooldown = 0;
  }

  /*
   * Scroll, then recycle through a cooldown when fully off the bottom.
   */
  void update() {
    if (live) {
      posY += speed;
      if ((posY - hgt * 0.5) > height) {
        live = false;
        cooldown = (int) random(minCool, maxCool + 1);
      }
    } else {
      cooldown--;
      if (cooldown <= 0) {
        respawn();
      }
    }
  }

  /*
   * Draw if live, slipped by this layer's parallax.
   */
  void display() {
    if (!live) return;
    float base = above ? world.cloudNearParallax : world.cloudFarParallax;
    float slip = world.parallaxShift(base, depth);
    pushStyle();
    rectMode(CENTER);
    noStroke();
    fill(grey, grey, grey, alpha);
    rect(posX + slip, posY, wid, hgt, cornerRad);
    popStyle();
  }
}
