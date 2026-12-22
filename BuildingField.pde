/*
 * BuildingField - pool of live buildings. Spawn, scroll, painter-sort, query.
 */

class BuildingField {
  World world;
  ArrayList<Building> towers;
  int poolSize;

  /*
   * Fill the city with a staggered first wave.
   *
   * input: world    owning scenery
   * input: poolSize how many buildings stay in play
   */
  BuildingField(World world, int poolSize) {
    this.world = world;
    this.poolSize = poolSize;
    towers = new ArrayList<Building>();
    for (int idx = 0; idx < poolSize; idx++) {
      towers.add(new Building(world, true));
    }
  }

  /*
   * Step every building.
   */
  void update() {
    for (int idx = 0; idx < towers.size(); idx++) {
      towers.get(idx).update();
    }
  }

  /*
   * Far-to-near draw so nearer prisms cover farther ones.
   */
  void display() {
    towers.sort(new java.util.Comparator<Building>() {
      public int compare(Building one, Building two) {
        return Float.compare(one.posY, two.posY);
      }
    });
    for (int idx = 0; idx < towers.size(); idx++) {
      Building tower = towers.get(idx);
      if (tower.live) tower.display();
    }
  }

  /*
   * Count of slots in the pool.
   *
   * @return pool length
   */
  int count() {
    return towers.size();
  }

  /*
   * Building at an index.
   *
   * input: index slot
   * @return that Building
   */
  Building getBuilding(int index) {
    return towers.get(index);
  }

  /*
   * A live rooftop in the upper-mid view, or null if none qualify.
   *
   * @return building or null
   */
  Building pickRooftop() {
    int[] live = new int[towers.size()];
    int qty = 0;
    for (int idx = 0; idx < towers.size(); idx++) {
      Building tower = towers.get(idx);
      if (tower.live && tower.posY > 40 && tower.posY < height * 0.55) {
        live[qty++] = idx;
      }
    }
    if (qty == 0) return null;
    return towers.get(live[(int) random(qty)]);
  }
}
