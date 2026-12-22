/*
  * DO NOT LAND
  * GAME 220
  * Ben Gooch
  * SU 26
  * Assignment 4
  */

Game session;

void setup() {
  size(1200, 800);
  session = new Game();
}

void draw() {
  session.update();
  session.display();
}

void mousePressed() {
  session.confirm();
}

void keyPressed() {
  if (key == ' ' || key == ENTER || key == RETURN) {
    session.confirm();
  }
  if (key == 'd' || key == 'D') {
    session.toggleDebug();
  }
}
