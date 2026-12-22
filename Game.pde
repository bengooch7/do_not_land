/*
 * Session manager
 *
 * Contains the world, courier, combat, radio, and game states.
 */

final int STATE_START = 0;
final int STATE_PLAY  = 1;
final int STATE_END   = 2;

class Game {
  World world;
  Player courier;
  Encounter combat;
  RadioBox radio;
  PFont titleType;
  PFont bodyType;
  int state;
  boolean missionWon;
  boolean showDebug;
  int playTick;
  int missionLen;

  /*
   * Set up game world, then set state for title card
   */
  Game() {
    world = new World();
    courier = new Player();
    combat = new Encounter(world, courier);
    radio = new RadioBox();
    titleType = createFont("DejaVu Sans Mono Bold Oblique", 56);
    bodyType = createFont("DejaVu Sans Mono Bold Oblique", 18);
    missionLen = 70 * 60;
    resetMission();
    state = STATE_START;
  }

  /*
   * Clear combat, radio, and courier for a new run. World keeps scrolling.
   */
  void resetMission() {
    combat.reset();
    radio.reset();
    courier.reset();
    playTick = 0;
    missionWon = false;
  }

  /*
   * Start gameplay loop
   */
  void startMission() {
    resetMission();
    state = STATE_PLAY;
  }

  /*
   * Step simulation. The city always moves; combat only runs in PLAY.
   */
  void update() {
    courier.update();
    world.update(courier.bank, courier.maxBank);

    if (state == STATE_PLAY) {
      playTick++;
      combat.playTick = playTick;
      combat.update();
      radio.tryTrigger(playTick);
      if (mousePressed || (keyPressed && key == ' ')) {
        courier.fire(combat, playTick);
      }
      radio.update();

      // Check if player died or time ran out
      if (courier.hull <= 0) {
        missionWon = false;
        state = STATE_END;
      } else if (playTick >= missionLen) {
        missionWon = true;
        state = STATE_END;
      }
    }
  }

  /*
   * Draw the frame in proper order: world below the courier, combat, courier, clouds above, HUD.
   */
  void display() {
    world.displayBelowPlayer();

    if (state != STATE_START) {
      combat.displayLayer(0);
      combat.displayAir();
    }

    if (!(state == STATE_PLAY && courier.flashing())) {
      courier.display();
    }

    world.displayAbovePlayer();

    // Draw over gameplay (HUD/cards)
    if (state == STATE_START) {
      drawStart();
    } else if (state == STATE_PLAY) {
      radio.display(bodyType);
      drawHud();
    } else {
      drawEnd();
    }
  }

  /*
   * Space / click: start, advance radio + fire, or restart.
   */
  void confirm() {
    if (state == STATE_START || state == STATE_END) {
      startMission();
      return;
    }
    if (state == STATE_PLAY) {
      radio.advance();
      courier.fire(combat, playTick);
    }
  }

  /*
   * Toggle the on-screen debug overlay.
   */
  void toggleDebug() {
    showDebug = !showDebug;
  }

  /*
   * Title card over the live city.
   */
  void drawStart() {
    wash(140);
    textAlign(CENTER, CENTER);
    fill(255);
    textFont(titleType);
    text("DO NOT LAND", width / 2, height / 2 - 70);
    textFont(bodyType);
    fill(230);
    text("Ben Gooch", width / 2, height / 2 - 10);
    fill(210);
    text("Take all directions from the tower?", width / 2, height / 2 + 28);
    fill(255, 220, 140);
    text("click or space to take off", width / 2, height / 2 + 80);
    fill(200);
    text("mouse steers         hold click / space to fire", width / 2, height / 2 + 118);
    drawCredit();
  }

  /*
   * Win / lose card.
   */
  void drawEnd() {
    wash(170);
    textAlign(CENTER, CENTER);
    textFont(titleType);
    if (missionWon) {
      fill(255);
      text("YOU DIDN'T LAND", width / 2, height / 2 - 50);
      textFont(bodyType);
      fill(230);
      text("The package is out of the city. Don't look back.", width / 2, height / 2 + 16);
    } else {
      fill(255, 80, 70);
      text("SIGNAL LOST", width / 2, height / 2 - 50);
      textFont(bodyType);
      fill(230);
      text("The funeral will be without a body.", width / 2, height / 2 + 16);
    }
    fill(255, 220, 140);
    text("click or space to fly it again", width / 2, height / 2 + 70);
    drawCredit();
  }

  /*
   * Hull bar and mission countdown.
   */
  void drawHud() {
    pushStyle();
    textAlign(LEFT, CENTER);
    textFont(bodyType);

    float barW = 220;
    float barH = 14;
    float barX = 28;
    float barY = 28;
    noStroke();
    fill(0, 140);
    rect(barX - 6, barY - 16, barW + 12, 36, 4);
    fill(40);
    rect(barX, barY, barW, barH);
    fill(200, 50, 45);
    rect(barX, barY, barW * constrain(courier.hull / courier.maxHull, 0, 1), barH);
    fill(255);
    text("HULL HEALTH", barX, barY - 8);

    int remain = max(0, (missionLen - playTick) / 60);
    textAlign(RIGHT, CENTER);
    fill(0, 140);
    noStroke();
    rect(width - 168, 12, 148, 36, 4);
    fill(255);
    text("CLEAR IN " + nf(remain, 2) + "s", width - 28, 30);

    if (showDebug) {
      textAlign(LEFT, BASELINE);
      fill(0);
      text("fps: " + int(frameRate), 50, height - 80);
      text("hostiles: " + combat.foeCount(), 50, height - 60);
      text("bank: " + int(courier.bank), 50, height - 40);
    }

    popStyle();
    drawCredit();
  }

  /*
   * shaded card for title and end cards.
   *
   * input: alpha 0–255 card opacity
   */
  void wash(int alpha) {
    pushStyle();
    noStroke();
    fill(0, alpha);
    rect(0, 0, width, height);
    popStyle();
  }

  /*
   * Designer credit in the lower right.
   */
  void drawCredit() {
    pushStyle();
    textAlign(RIGHT, BASELINE);
    textFont(bodyType, 16);
    fill(20, 180);
    text("Designed by Ben Gooch", width - 24, height - 16);
    text("DO NOT LAND game", width - 24, height - 36);
    popStyle();
  }
}
