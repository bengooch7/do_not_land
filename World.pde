/*
 * World - scrolling city: ground strips, buildings, clouds, and bank-driven parallax.
 */

class World {
  float scrollY;
  float viewDrift;
  float maxDrift;
  float centerX;
  float stripWidth;
  int stripHgt;
  float scrollSpd;
  float groundParallax;
  float cloudFarParallax;
  float cloudNearParallax;
  ArrayList<PImage> strips;
  BuildingField city;
  CloudField sky;

  /*
   * Allocate strips, city, and sky for the current window.
   */
  World() {
    stripHgt = 400;
    scrollSpd = 1;
    scrollY = 0;
    centerX = width / 2.0;
    maxDrift = width / 4.0;
    stripWidth = width + width / 2;
    groundParallax = 0.90;
    cloudFarParallax = 0.75;
    cloudNearParallax = 1.25;
    viewDrift = 0;
    strips = new ArrayList<PImage>();
    int count = height / stripHgt + 1;
    for (int idx = count - 1; idx >= 0; idx--) {
      strips.add(nextStrip());
    }
    city = new BuildingField(this, 12);
    sky = new CloudField(this);
  }

  /*
   * Lateral screen shift for a depth layer. Nearer depth slips more.
   *
   * input: base  layer parallax (0 = none)
   * input: depth 0..1 extra slip inside the layer
   * @return pixels to add to world X
   */
  float parallaxShift(float base, float depth) {
    return viewDrift * (base + 0.2 * depth);
  }

  /*
   * Bank the view, scroll strips, then step buildings and clouds.
   *
   * input: bank    courier bank in degrees
   * input: maxBank courier max bank (for normalizing drift)
   */
  void update(float bank, float maxBank) {
    float tilt = constrain(bank / maxBank, -1, 1);
    viewDrift = round(-tilt * maxDrift);

    scrollY += scrollSpd;
    while (scrollY >= stripHgt) {
      scrollY -= stripHgt;
      strips.remove(strips.size() - 1);
      strips.add(0, nextStrip());
    }

    city.update();
    sky.update();
  }

  /*
   * Ground, buildings, and clouds behind the courier.
   */
  void displayBelowPlayer() {
    imageMode(CORNER);
    float groundCX = centerX + parallaxShift(groundParallax, 0);
    float stripX = round(groundCX - stripWidth * 0.5);
    for (int idx = 0; idx < strips.size(); idx++) {
      float locY = (idx - 1) * stripHgt + scrollY;
      image(strips.get(idx), stripX, locY);
    }
    city.display();
    sky.displayBelowPlayer();
  }

  /*
   * Clouds in front of the courier.
   */
  void displayAbovePlayer() {
    sky.displayAbovePlayer();
  }

  /*
   * One flat color strip. Buildings are live, not baked in.
   *
   * @return raster of stripWidth x stripHgt
   */
  PImage nextStrip() {
    color dirt = color(random(0, 90), random(100, 255), random(0, 90));
    PGraphics slice = createGraphics(int(stripWidth), stripHgt);
    slice.beginDraw();
    slice.background(dirt);
    slice.endDraw();
    return slice.get();
  }
}
