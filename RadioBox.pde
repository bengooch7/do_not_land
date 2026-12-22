/*
 * Radio - Star Fox–style overlay plus the mission script.
 * Combat does not pause while a line types.
 */

class RadioScript {
  int[] frames;
  String[] speakers;
  String[] lines;

  /*
   * The short courier script.
   *
   * return: loaded script
   */
  RadioScript() {
    frames = new int[] { 40, 480, 960, 1500, 2220, 2940, 3720 };
    speakers = new String[] {
      "TOWER", "UNKNOWN", "TOWER", "UNKNOWN", "TOWER", "UNKNOWN", "UNKNOWN"
    };
    lines = new String[] {
      "Courier 7, you are cleared to land. Bay 4. Acknowledge.",
      "Do not land. Repeat: do not land.",
      "Ignore that channel. The turrets are a scheduled drill.",
      "Those are not a drill. The package is why they woke up.",
      "Courier 7, land now or we will bring you down.",
      "Keep the nose up. Get it out of the city.",
      "You're clear of the grid. Don't look back."
    };
  }
}

class RadioBox {
  RadioScript script;
  String speaker;
  String fullText;
  int charsShown;
  boolean active;
  boolean waitingAdvance;
  int nextLine;

  /*
   * Empty radio, script loaded.
   */
  RadioBox() {
    reset();
  }

  /*
   * Clear the overlay and rewind the script.
   */
  void reset() {
    script = new RadioScript();
    speaker = "";
    fullText = "";
    charsShown = 0;
    active = false;
    waitingAdvance = false;
    nextLine = 0;
  }

  /*
   * Start a line (typewriter from the first character).
   *
   * input: who  speaker tag
   * input: line full text
   */
  void show(String who, String line) {
    speaker = who;
    fullText = line;
    charsShown = 0;
    active = true;
    waitingAdvance = false;
  }

  /*
   * Advance the typewriter. Long lines tick two characters per frame.
   */
  void update() {
    if (!active) return;
    if (charsShown < fullText.length()) {
      charsShown += (fullText.length() > 48) ? 2 : 1;
      if (charsShown >= fullText.length()) {
        charsShown = fullText.length();
        waitingAdvance = true;
      }
    }
  }

  /*
   * If idle and the next beat's frame has arrived, show it.
   *
   * input: frame mission frame
   */
  void tryTrigger(int frame) {
    if (active) return;
    if (nextLine >= script.frames.length) return;
    if (frame >= script.frames[nextLine]) {
      show(script.speakers[nextLine], script.lines[nextLine]);
      nextLine++;
    }
  }

  /*
   * Click / space: finish typing, or dismiss a finished line.
   */
  void advance() {
    if (!active) return;
    if (charsShown < fullText.length()) {
      charsShown = fullText.length();
      waitingAdvance = true;
      return;
    }
    active = false;
    waitingAdvance = false;
  }

  /*
   * Draw the transmission panel if a line is up.
   *
   * input: bodyType UI font
   */
  void display(PFont bodyType) {
    if (!active) return;

    float boxW = 760;
    float boxH = 110;
    float boxX = (width - boxW) * 0.5;
    float boxY = height - boxH - 36;

    pushStyle();
    fill(8, 12, 18, 210);
    stroke(255, 220, 140);
    strokeWeight(2);
    rect(boxX, boxY, boxW, boxH, 6);

    boolean tower = speaker.equals("TOWER");
    fill(tower ? color(70, 140, 200) : color(200, 80, 60));
    noStroke();
    rect(boxX, boxY, 150, 26, 6, 0, 0, 0);
    fill(255);
    textAlign(LEFT, CENTER);
    textFont(bodyType, 16);
    text(speaker, boxX + 12, boxY + 13);

    String shown = fullText.substring(0, constrain(charsShown, 0, fullText.length()));
    fill(235);
    textAlign(LEFT, TOP);
    textFont(bodyType, 18);
    text(shown, boxX + 18, boxY + 38, boxW - 36, boxH - 48);

    if (waitingAdvance) {
      fill(255, 220, 140);
      textAlign(RIGHT, BOTTOM);
      textFont(bodyType, 14);
      text("click / space", boxX + boxW - 14, boxY + boxH - 8);
    }
    popStyle();
  }
}
