/*
 * Plane
 *
 * Player extends this. Interceptor holds one and paints it hostile.
 */

class Plane {
  float posX;
  float posY;
  float bank;
  float maxSpd;
  float maxBank;
  float rollRate;
  float arriveRad;
  float edgePad;
  color fuseFill;
  color wingFill;
  color stabFill;
  color finFill;
  color canopyFill;
  color lineCol;
  float finHgt;

  /*
   * Courier-painted craft at a spawn point.
   *
   * input: posX screen X
   * input: posY screen Y
   */
  Plane(float posX, float posY) {
    this.posX = posX;
    this.posY = posY;
    bank = 0;
    maxSpd = 14;
    maxBank = 90;
    rollRate = 6;
    arriveRad = 8;
    edgePad = 70;
    finHgt = 18;
    paintCourier();
  }

  /*
   * Grey courier livery.
   */
  void paintCourier() {
    fuseFill = color(200);
    wingFill = color(180);
    stabFill = color(180);
    finFill = color(170);
    canopyFill = color(120, 180, 220, 200);
    lineCol = color(40);
  }

  /*
   * Red interceptor livery.
   */
  void paintHostile() {
    fuseFill = color(160, 48, 42);
    wingFill = color(120, 32, 28);
    stabFill = color(120, 32, 28);
    finFill = color(90, 24, 22);
    canopyFill = color(220, 80, 50, 220);
    lineCol = color(30, 8, 8);
  }

  /*
   * Seek a point at capped speed. Level out on arrival; otherwise bank to max.
   *
   * input: tgtX pointer X
   * input: tgtY pointer Y
   */
  void chase(float tgtX, float tgtY) {
    float offX = tgtX - posX;
    float offY = tgtY - posY;
    float gap = dist(0, 0, offX, offY);

    if (gap <= arriveRad) {
      rollToward(0);
      return;
    }

    float step = min(maxSpd, gap);
    posX += (offX / gap) * step;
    posY += (offY / gap) * step;
    posX = constrain(posX, edgePad, width - edgePad);
    posY = constrain(posY, edgePad, height - edgePad);

    float targetBank = (offX < 0) ? -maxBank : maxBank;
    rollToward(targetBank);
  }

  /*
   * Step bank toward a target at rollRate degrees per frame.
   *
   * input: targetBank desired bank
   */
  void rollToward(float targetBank) {
    float error = targetBank - bank;
    bank += constrain(error, -rollRate, rollRate);
  }

  /*
   * Draw at identity scale and rotation.
   */
  void display() {
    display(1, 0);
  }

  /*
   * Draw the model at this craft's position.
   *
   * input: scl uniform scale
   * input: rot extra rotation (radians); PI flips an interceptor toward the courier
   */
  void display(float scl, float rot) {
    pushMatrix();
    translate(posX, posY);
    scale(scl);
    rotate(rot);
    drawModel(bank);
    popMatrix();
  }

  /*
   * Roll a rest-pose wing point about the fuselage.
   *
   * input: restX rest-pose X (positive = right wing)
   * input: restY rest-pose Y along the body
   * input: bankDeg bank in degrees, any angle
   * @return PVector(locX, locY, depth)
   */
  PVector wingPoint(float restX, float restY, float bankDeg) {
    float ang = radians(bankDeg);
    float locX = restX * cos(ang);
    float locY = restY;
    float dep = -restX * sin(ang);
    return new PVector(locX, locY, dep);
  }

  /*
   * Fuselage silhouette.
   */
  void drawBody() {
    fill(fuseFill);
    stroke(lineCol);
    strokeWeight(1);
    beginShape();
    vertex(0, 0);
    quadraticVertex(-10, -10, -12, -100);
    quadraticVertex(0, -120, 12, -100);
    quadraticVertex(10, -10, 0, 0);
    endShape(CLOSE);
  }

  /*
   * Left wing.
   *
   * input: bankDeg current bank
   */
  void drawLeftWing(float bankDeg) {
    PVector tipF = wingPoint(-100, -40, bankDeg);
    PVector tipA = wingPoint(-100, -30, bankDeg);
    PVector rootF = wingPoint(-8, -80, bankDeg);
    PVector rootA = wingPoint(-8, -50, bankDeg);
    PVector ctlP = wingPoint(-5, -55, bankDeg);

    fill(wingFill);
    stroke(lineCol);
    strokeWeight(1);
    beginShape();
    vertex(tipF.x, tipF.y);
    vertex(rootF.x, rootF.y);
    quadraticVertex(ctlP.x, ctlP.y, rootA.x, rootA.y);
    vertex(tipA.x, tipA.y);
    endShape(CLOSE);
  }

  /*
   * Right wing.
   *
   * input: bankDeg current bank
   */
  void drawRightWing(float bankDeg) {
    PVector tipF = wingPoint(100, -40, bankDeg);
    PVector tipA = wingPoint(100, -30, bankDeg);
    PVector rootF = wingPoint(8, -80, bankDeg);
    PVector rootA = wingPoint(8, -50, bankDeg);
    PVector ctlP = wingPoint(5, -55, bankDeg);

    fill(wingFill);
    stroke(lineCol);
    strokeWeight(1);
    beginShape();
    vertex(tipF.x, tipF.y);
    vertex(rootF.x, rootF.y);
    quadraticVertex(ctlP.x, ctlP.y, rootA.x, rootA.y);
    vertex(tipA.x, tipA.y);
    endShape(CLOSE);
  }

  /*
   * Half-width of the fuselage near the canopy. Glass is pinned to this.
   *
   * @return 11 px
   */
  float bodyOutlineX() {
    return 11;
  }

  /*
   * Windscreen X
   *
   * input: restX rest-pose canopy X
   * input: bankDeg bank in degrees
   * @return screen X on the fuselage
   */
  float canopyX(float restX, float bankDeg) {
    float edge = bodyOutlineX();
    float ang = radians(bankDeg);
    float locX = edge * sin(ang) + restX * cos(ang);
    return constrain(locX, -edge, edge);
  }

  /*
   * True when the glass is on the camera side of the fuselage (cos > 0).
   *
   * input: bankDeg bank in degrees
   * @return true if cockpit draws on top of the body
   */
  boolean cockpitOnTop(float bankDeg) {
    return cos(radians(bankDeg)) > 0;
  }

  /*
   * Windscreen. Only X is transformed.
   *
   * input: bankDeg current bank
   */
  void drawCockpit(float bankDeg) {
    pushStyle();
    fill(canopyFill);
    stroke(lineCol);
    strokeWeight(1);
    beginShape();
    vertex(canopyX(0, bankDeg), -95);
    quadraticVertex(canopyX(-2, bankDeg), -95, canopyX(-6, bankDeg), -92);
    vertex(canopyX(-5, bankDeg), -100);
    quadraticVertex(canopyX(-3, bankDeg), -105, canopyX(0, bankDeg), -105);
    quadraticVertex(canopyX(3, bankDeg), -105, canopyX(5, bankDeg), -100);
    vertex(canopyX(6, bankDeg), -92);
    quadraticVertex(canopyX(2, bankDeg), -95, canopyX(0, bankDeg), -95);
    endShape(CLOSE);
    popStyle();
  }

  /*
   * Vertical fin. Level flight collapses it to a spine line.
   *
   * input: bankDeg current bank
   */
  void drawVerticalFin(float bankDeg) {
    float yAft = -2;
    float yFwdRoot = -15;
    float yFwdEdge = (yFwdRoot + yAft) * 0.5;
    float tipX = finHgt * sin(radians(bankDeg));

    float aftRootX = 0;
    float aftRootY = yAft;
    float aftEdgeX = tipX;
    float aftEdgeY = yAft;
    float fwdEdgeX = tipX;
    float fwdEdgeY = yFwdEdge;
    float fwdRootX = 0;
    float fwdRootY = yFwdRoot;

    pushStyle();
    fill(finFill);
    stroke(lineCol);
    strokeWeight(1);
    beginShape();
    vertex(aftRootX, aftRootY);
    vertex(aftEdgeX, aftEdgeY);
    vertex(fwdEdgeX, fwdEdgeY);
    vertex(fwdRootX, fwdRootY);
    endShape(CLOSE);

    if (abs(tipX) < 1.5) {
      stroke(lineCol);
      strokeWeight(2);
      line(fwdRootX, fwdRootY, aftRootX, aftRootY);
    }
    popStyle();
  }

  /*
   * Left stabilizer — main wing at 0.35 scale.
   *
   * input: bankDeg current bank
   */
  void drawLeftStab(float bankDeg) {
    pushMatrix();
    translate(0, 15);
    scale(0.35);
    drawLeftWing(bankDeg);
    popMatrix();
  }

  /*
   * Right stabilizer.
   *
   * input: bankDeg current bank
   */
  void drawRightStab(float bankDeg) {
    pushMatrix();
    translate(0, 15);
    scale(0.35);
    drawRightWing(bankDeg);
    popMatrix();
  }

  /*
   * Painter-ordered model. Far parts first, then fuselage, then near parts.
   *
   * input: bankDeg current bank
   */
  void drawModel(float bankDeg) {
    float sine = sin(radians(bankDeg));
    float leftZ = -(-100) * sine;
    float rightZ = -(100) * sine;
    float finZ = finHgt * cos(radians(bankDeg));

    if (!cockpitOnTop(bankDeg)) drawCockpit(bankDeg);
    if (leftZ < 0) drawLeftWing(bankDeg);
    if (rightZ < 0) drawRightWing(bankDeg);
    if (leftZ < 0) drawLeftStab(bankDeg);
    if (rightZ < 0) drawRightStab(bankDeg);
    if (finZ < 0) drawVerticalFin(bankDeg);

    drawBody();

    if (leftZ >= 0) drawLeftWing(bankDeg);
    if (rightZ >= 0) drawRightWing(bankDeg);
    if (leftZ >= 0) drawLeftStab(bankDeg);
    if (rightZ >= 0) drawRightStab(bankDeg);
    if (finZ >= 0) drawVerticalFin(bankDeg);
    if (cockpitOnTop(bankDeg)) drawCockpit(bankDeg);
  }
}
