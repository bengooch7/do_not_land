/*
 * Encounter - hostiles, shots, spawn cadence, and hit resolution.
 */

class Encounter {
  World world;
  Player courier;
  ArrayList<Hostile> foes;
  ArrayList<Shot> shots;
  int nextJet;
  int nextGun;
  int playTick;
  int missionLen;

  /*
   * Empty encounter bound to a city and a courier.
   *
   * input: world   scenery (turrets sit on it)
   * input: courier the player craft
   */
  Encounter(World world, Player courier) {
    this.world = world;
    this.courier = courier;
    missionLen = 70 * 60;
    reset();
  }

  /*
   * Clear lists and reset spawn clocks.
   */
  void reset() {
    foes = new ArrayList<Hostile>();
    shots = new ArrayList<Shot>();
    nextJet = 80;
    nextGun = 140;
    playTick = 0;
  }

  /*
   * Spawn, step, collide, sweep.
   */
  void update() {
    spawn();
    for (int idx = 0; idx < foes.size(); idx++) {
      foes.get(idx).update();
    }
    for (int idx = 0; idx < shots.size(); idx++) {
      shots.get(idx).update();
    }
    resolve();
    sweep();
  }

  /*
   * Add a projectile to the live list.
   *
   * input: shot the new Shot
   */
  void addShot(Shot shot) {
    shots.add(shot);
  }

  /*
   * How many hostiles are in the list (including dying this frame).
   *
   * @return list size
   */
  int foeCount() {
    return foes.size();
  }

  /*
   * Timed interceptor and turret waves. Cadence tightens over the mission.
   */
  void spawn() {
    if (playTick >= nextJet) {
      float locX = random(90, width - 90);
      foes.add(new Interceptor(this, locX, -50));
      float pace = map(playTick, 0, missionLen, 90, 50);
      nextJet = playTick + (int) random(pace, pace + 50);
    }

    if (playTick >= nextGun) {
      spawnTurret();
      float pace = map(playTick, 0, missionLen, 130, 80);
      nextGun = playTick + (int) random(pace, pace + 70);
    }
  }

  /*
   * Place a turret on a rooftop, or above the view if none qualify.
   */
  void spawnTurret() {
    Building roof = world.city.pickRooftop();
    if (roof == null) {
      foes.add(new GroundTurret(this, world, random(120, width - 120), -40));
      return;
    }
    float locX = roof.posX;
    float locY = roof.posY - roof.bldHight * 0.45;
    foes.add(new GroundTurret(this, world, locX, locY));
  }

  /*
   * Player shots vs hostiles, rams, and enemy shots vs courier.
   */
  void resolve() {
    for (int idx = 0; idx < foes.size(); idx++) {
      Hostile foe = foes.get(idx);
      if (!foe.live) continue;
      for (int col = 0; col < shots.size(); col++) {
        Shot shot = shots.get(col);
        if (shot.fromHero) foe.hit(shot);
      }
      if (foe.hitsPlayer(courier.posX, courier.posY, courier.hitRad)) {
        courier.damage(foe.ramDamage());
      }
    }

    for (int idx = 0; idx < shots.size(); idx++) {
      Shot shot = shots.get(idx);
      if (!shot.live || shot.fromHero) continue;
      if (dist(shot.posX, shot.posY, courier.posX, courier.posY) < shot.rad + courier.hitRad) {
        shot.live = false;
        courier.damage(shot.dmg);
      }
    }
  }

  /*
   * Clear dead hostiles and old shots.
   */
  void sweep() {
    for (int idx = foes.size() - 1; idx >= 0; idx--) {
      if (!foes.get(idx).live) foes.remove(idx);
    }
    for (int idx = shots.size() - 1; idx >= 0; idx--) {
      if (!shots.get(idx).live) shots.remove(idx);
    }
  }

  /*
   * Hostiles on a draw layer (0 = ground, 1 = air).
   *
   * input: layer 0 or 1
   */
  void displayLayer(int layer) {
    for (int idx = 0; idx < foes.size(); idx++) {
      Hostile foe = foes.get(idx);
      if (foe.layer() == layer) foe.display();
    }
  }

  /*
   * Air hostiles then all shots.
   */
  void displayAir() {
    displayLayer(1);
    for (int idx = 0; idx < shots.size(); idx++) {
      shots.get(idx).display();
    }
  }
}
