/*
 * Each building is drawn as a single "live" rooftop prism.
 *
 * Perspective based on camera-center X
 */

class Building {
  World world;
  float posX;
  float posY;
  float bldWidth;
  float bldHight;
  float topInset;
  float red;
  float grn;
  float blu;
  boolean live;

  float minWidth, maxWidth;
  float minHgt, maxHgt;
  float maxRoofLift;
  float lateralFactor;

  float baseR, baseCX, baseCY, baseW, baseH, baseL, baseT, baseB;
  float roofCX, roofCY, roofW, roofH, roofL, roofR, roofT, roofB;
  float viewX;

  /*
   * Spawn one building, optionally scattered down the current view.
   *
   * input: world   cityscape object (parallax + scroll)
   * input: scatter true = place anywhere on screen; false = recycle above the top
   */
  Building(World world, boolean scatter) {
    this.world = world;
    minWidth = 50;
    maxWidth = 120;
    minHgt = 50;
    maxHgt = 140;
    maxRoofLift = 55;
    lateralFactor = 0.22;
    spawn(scatter);
  }

  /*
   * Random new size, color, and position. Smaller topInset = taller = stronger lean.
   *
   * input: scatter true = place along the current view
   */
  void spawn(boolean scatter) {
    float inset = random(0.5, 0.9);
    float tallness = map(inset, 0.5, 0.9, 1.0, 0.0);

    float boxW = random(minWidth, maxWidth);
    float boxH = random(minHgt, maxHgt);
    float halfSpan = world.stripWidth * 0.45; // Strips are wider than screen, so not just width/2
                                              // using * 0.45 to allow buffer on edges
    float locX = random(world.centerX - halfSpan, world.centerX + halfSpan);
    float locY;
    if (scatter) {
      float yMin = -boxH - tallness * 200;
      float yMax = height + boxH;
      locY = random(yMin, yMax);
    } else {
      locY = -boxH - random(20, 120) - tallness * 180;
    }

    posX = locX;
    posY = locY;
    bldWidth = boxW;
    bldHight = boxH;
    topInset = inset;
    red = random(40, 220);
    grn = random(40, 220);
    blu = random(40, 220);
    live = true;
  }

  /*
   * Scroll with the ground; recycle when fully below the view.
   */
  void update() {
    if (!live) return;
    posY += world.scrollSpd;
    if (posY - bldHight * 0.5 > height + 40) {
      spawn(false);
    }
  }

  /*
   * Draw the prism: base, far faces, near faces, roof.
   */
  void display() {
    layout();

    color body = color(red, grn, blu);
    color shadeBack  = lerpColor(body, color(0), 0.45);
    color shadeLeft  = lerpColor(body, color(0), 0.32);
    color shadeRight = lerpColor(body, color(0), 0.22);
    color shadeFront = lerpColor(body, color(0), 0.12);

    pushStyle();
    rectMode(CENTER);
    stroke(0);
    strokeWeight(2);

    drawBase(body);
    drawBack(shadeBack);
    if (viewX >= baseCX) {
      drawLeft(shadeLeft);
      drawRight(shadeRight);
    } else {
      drawRight(shadeRight);
      drawLeft(shadeLeft);
    }
    drawFront(shadeFront);
    drawTop(body);

    popStyle();
  }

  /*
   * Calculate roof offset and all eight corners for this frame.
   *
   * Roof X depends only on lateral distance from view center.
   * Roof Y lift decreases when the footprint is near (viewX, height-80).
   */
  void layout() {
    viewX = width * 0.5;
    float camY = height - 80;

    baseCX = posX + world.parallaxShift(world.groundParallax, 0);
    baseCY = posY;
    baseW = bldWidth;
    baseH = bldHight;
    float inset = topInset;
    float tallness = map(inset, 0.5, 0.9, 1.0, 0.25);
    float lat = baseCX - viewX;
    roofCX = baseCX + lat * lateralFactor * tallness;

    float distToCam = dist(baseCX, baseCY, viewX, camY);
    float nearOverhead = constrain(1.0 - distToCam / 350.0, 0, 1);
    float far = 1.0 - nearOverhead;
    roofCY = baseCY - maxRoofLift * tallness * far;

    roofW = baseW * inset;
    roofH = baseH * inset;

    baseL = baseCX - baseW * 0.5;
    baseR = baseCX + baseW * 0.5;
    baseT = baseCY - baseH * 0.5;
    baseB = baseCY + baseH * 0.5;

    roofL = roofCX - roofW * 0.5;
    roofR = roofCX + roofW * 0.5;
    roofT = roofCY - roofH * 0.5;
    roofB = roofCY + roofH * 0.5;
  }

  /*
   * Footprint rectangle.
   *
   * input: fillCol face color
   */
  void drawBase(color fillCol) {
    fill(fillCol);
    rect(baseCX, baseCY, baseW, baseH);
  }

  /*
   * Roof rectangle.
   *
   * input: fillCol face color
   */
  void drawTop(color fillCol) {
    fill(fillCol);
    rect(roofCX, roofCY, roofW, roofH);
  }

  /*
   * North face: top edge of roof to top edge of base.
   *
   * input: fillCol face color
   */
  void drawBack(color fillCol) {
    fill(fillCol);
    quad(roofL, roofT, roofR, roofT, baseR, baseT, baseL, baseT);
  }

  /*
   * South face: bottom edge of roof to bottom edge of base.
   *
   * input: fillCol face color
   */
  void drawFront(color fillCol) {
    fill(fillCol);
    quad(roofL, roofB, roofR, roofB, baseR, baseB, baseL, baseB);
  }

  /*
   * West face.
   *
   * input: fillCol face color
   */
  void drawLeft(color fillCol) {
    fill(fillCol);
    quad(roofL, roofT, roofL, roofB, baseL, baseB, baseL, baseT);
  }

  /*
   * East face.
   *
   * input: fillCol face color
   */
  void drawRight(color fillCol) {
    fill(fillCol);
    quad(roofR, roofT, roofR, roofB, baseR, baseB, baseR, baseT);
  }
}
