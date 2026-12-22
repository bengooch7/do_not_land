
/*
 * CloudField, two pools: three far clouds, one near cloud.
 */

class CloudField {
  ArrayList<Cloud> farPool;
  ArrayList<Cloud> nearPool;

  /*
   * Build both layers.
   *
   * input: world scenery that owns parallax
   */
  CloudField(World world) {
    farPool = new ArrayList<Cloud>();
    nearPool = new ArrayList<Cloud>();
    for (int idx = 0; idx < 3; idx++) {
      farPool.add(new Cloud(world, false));
    }
    nearPool.add(new Cloud(world, true));
  }

  /*
   * Step every cloud in both layers.
   */
  void update() {
    for (int idx = 0; idx < farPool.size(); idx++) {
      farPool.get(idx).update();
    }
    for (int idx = 0; idx < nearPool.size(); idx++) {
      nearPool.get(idx).update();
    }
  }

  /*
   * Clouds behind the courier.
   */
  void displayBelowPlayer() {
    for (int idx = 0; idx < farPool.size(); idx++) {
      farPool.get(idx).display();
    }
  }

  /*
   * Clouds in front of the courier.
   */
  void displayAbovePlayer() {
    for (int idx = 0; idx < nearPool.size(); idx++) {
      nearPool.get(idx).display();
    }
  }
}
