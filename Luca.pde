// A class to create Luca objects (cells) and provide all of its functionality

PVector force = new PVector();
PVector sum;

class Luca
{
  // Attributes
  //String diet;
  float cell_w;
  float cell_h;
  PVector loc;
  PVector vel;
  PVector acc;
  float speed;
  float stam;
  float rep_rate;
  //boolean can_move = true;
  float mass;

  Species spec;

  ArrayList<Luca> children;
  Luca parent;

  // For moveRandom method
  PVector dest;
  PVector dir;
  float rand;

  ArrayList<Float> xCoor;
  ArrayList<Float> yCoor;
  
  ArrayList<Luca> contacts;
  
  PVector fric;
  float c = 0.01;
  float normal = 1;
  float fricMag = c*normal;

  Food closest_food;

  float lifespan;

  float hunger;

  //boolean can_seek;

  float timex;
  float timey;

  float mut_rate;

  float top_speed;

  float wanderTheta;

  float max_force;

  float max_hunger;

  float split_thresh;

  float life_remaining;

  float rep_prog;

  float mut_range = 5;

  float fitness;

  float food_eaten;
  
  color col;

  float seek_force;

  float sense_range;

  float flock_force;


  DNA dna;

  // Default constructor
  Luca()
  {
    // Spawns in center of screen
    this.loc = new PVector(width - 100, height - 100);
    this.vel = new PVector(0, 0);
    this.acc = new PVector(0, 0);

    this.dna = new DNA();

    
    // Steering vectors are divided by mass in applyForce(). Keep enough
    // force to accelerate cells promptly at their current mass.
    this.max_force = 2.0;
    
    // If the luca's go in circles around food, increase max_force

    this.top_speed = map(dna.genes[0], 0, 1, 7, 11);
    this.cell_w = map(dna.genes[1], 0, 1, 13, 17);
    this.rep_rate = map(dna.genes[2], 0, 1, 30, 45);
    this.lifespan = map(dna.genes[3], 0, 1, 900, 1300);
    this.max_hunger = map(dna.genes[4], 0, 1, 180, 260);
    this.mut_rate = map(dna.genes[5], 0, 1, 0.02, 0.05);
    this.split_thresh = map(dna.genes[6], 0, 1, 55, 80);
    this.seek_force = map(dna.genes[7], 0, 1, 10, 16);
    this.sense_range = map(dna.genes[8], 0, 1, 260, 420);
    this.flock_force = map(dna.genes[9], 0, 1, 0.6, 1.0);
    // Keep the established movement response while making the initial prey smaller.
    this.mass = 64656.70908252886 / (9 * 9 * 9);
    this.parent = null;
    this.children = new ArrayList<Luca>();
    //this.dest = null;
    this.xCoor = new ArrayList<Float>();
    this.yCoor = new ArrayList<Float>();
    this.spec = null;
    this.contacts = new ArrayList<Luca>();
    this.closest_food = null;
    this.life_remaining = lifespan;
    this.hunger = 0;
    //this.can_seek = true;
    this.timex = random(1000);
    this.timey = random(1000);
    //this.wanderTheta = random(0, 2*PI);
    if(!(this instanceof Predator))
    {
      all_prey.add(this);
    }
    this.rep_prog = 12;
    this.stam = this.split_thresh - 10;
    this.col = new_spec_col;
  }
  // Constructor with parameters
  Luca(float x, float y, Luca parent)
  {
    this();
    this.loc = new PVector(x, y);
    this.parent = parent;
    parent.children.add(this);
    this.spec = parent.spec;
    this.col = parent.col;
    this.dna = parent.dna.copy();
    this.mut_rate = parent.mut_rate;
    this.mutate();
    if(!(this instanceof Predator))
    {
      float offset = 0.1f;
      this.top_speed = map(dna.genes[0], 0, 1, parent.top_speed * (1 - offset), parent.top_speed * (1 + offset));
      this.cell_w = map(dna.genes[1], 0, 1, parent.cell_w * (1 - .5*offset), parent.cell_w * (1 + .5*offset)); // 15
      this.rep_rate = map(dna.genes[2], 0, 1, parent.rep_rate * (1 - offset), parent.rep_rate * (1 + offset)); // 25
      this.lifespan = map(dna.genes[3], 0, 1, parent.lifespan * (1 - offset), parent.lifespan * (1 + offset)); // 150
      this.max_hunger = map(dna.genes[4], 0, 1, parent.max_hunger * (1 - offset), parent.max_hunger * (1 + offset)); // 500
      this.mut_rate = map(dna.genes[5], 0, 1, 0.02, 0.05);
      this.split_thresh = map(dna.genes[6], 0, 1, parent.split_thresh * (1 - offset), parent.split_thresh * (1 + offset)); // 30
      this.seek_force = map(dna.genes[7], 0, 1, parent.seek_force * (1 - .1*offset), parent.seek_force * (1 + .1*offset));
      this.sense_range = map(dna.genes[8], 0, 1, parent.sense_range * (1 - .1*offset), parent.sense_range * (1 + .1*offset));
      this.flock_force = map(dna.genes[9], 0, 1, parent.flock_force * (1 - .1*offset), parent.flock_force * (1 + .1*offset));
      this.rep_prog = random(0, 3);
    }
    this.stam = 0;
    this.rep_prog = 0;
  }

  void mutate()
  {
    for(int i = 0; i < this.dna.genes.length; i++)
    {
      if(random(1) < this.mut_rate)
      {
        this.dna.genes[i] = this.dna.genes[i] + random(-0.08f, 0.08f);
        this.dna.genes[i] = constrain(this.dna.genes[i], 0, 1);
      }
    }
  }

  void applyRepeller(Predator p)
  {
    force = p.repel(this);
    this.applyForce(force);
  }
  
  void fitness()
  {
    this.fitness += pow((.25*this.food_eaten), 2);
    this.fitness += pow(this.children.size(), 2);
  }
  
  /*
  // Copilot helped with this method
  PVector reynoldsWander()
  {
    float wanderR = 50; // Radius for our "wander circle"
    float wanderD = 200; // Distance for our "wander circle"
    float change = 0.3;
    wanderTheta += random(-change,change); // Randomly change wander theta

    // Now we have to calculate the new location to steer towards on the wander circle
    PVector circleloc = this.vel.copy(); // Start with velocity
    circleloc.normalize(); // Normalize to get heading
    circleloc.mult(wanderD); // Multiply by distance
    circleloc.add(this.loc); // Make it relative to boid's location
    
    float h = this.vel.heading(); // We could be moving in any direction so this is irrelevant
    
    // Now calculate the new target point on the circle, which is offset using wanderTheta
    PVector target = circleloc.add(wanderR*cos(wanderTheta+h), wanderR*sin(wanderTheta+h));

    // And steer towards it
    PVector steer = PVector.sub(target, this.loc);
    steer.limit(.2);
    return steer;
  }
  */

/*
  // A method to wander in randomly changing directions according to a noise function (Perlin noise) and time, using the map fuction to map the noise value to a range of angles
  PVector wander()
  {    
    force = new PVector(map(noise(this.timex), 0, 1, -width/2, width/2), map(noise(this.timey), 0, 1, -height/2, height/2));
    
    force.normalize();
    force.mult(this.max_force);

    this.timex += 1.5;
    this.timey += 1.5;

    return force;
  }
*/

  // The wander method that instead applys a force to the Luca

  void applyBehaviors()
  {
    if(this.spec != null && this.spec.flockingEnabled)
    {
      this.applyFlockingBehaviors();
    }

    // Seek food
    force = this.seekClosest();
    if(force != null /*&& this.can_seek*/ && force.magSq() > 0)
    {
        float hungerRatio = constrain(this.hunger / this.max_hunger, 0, 1);
        float hungerDrive = map(hungerRatio, 0, 1, 0.45, 1.0);

        force.mult(hungerDrive * this.seek_force);
        this.applyForce(force);
    }

    // Evade predators
    force = new PVector();
    for(Predator p: all_predators)
    {
        force.add(p.repel(this));
    }

    force.limit(this.max_force * this.mass);

    // Highest priority
    force.mult(1.5);
    this.applyForce(force);

    // Move away from walls
    force = this.wallForce();
    if(!(this instanceof Predator))
    {

      force.mult(1.2);
      this.applyForce(force);
    }
  }

  void applyFlockingBehaviors()
  {
    // Apply each flocking behavior once per frame, scaled by its own weight.
    PVector[] flocking = this.flock();
    for(int i = 0; i < flocking.length; i++)
    {
      flocking[i].mult(this.flock_force);
      this.applyForce(flocking[i]);
    }
  }

  PVector seek(PVector target)
  {
    force = PVector.sub(target, this.loc);
    force.normalize();
    force.mult(this.top_speed);
    force.sub(this.vel);
    force.limit(this.max_force*this.mass);
    return force;
  }

PVector[] flock()
{
  PVector sep = separate();
  PVector ali = align();
  PVector coh = cohesion();

  sep.mult(1.4);
  ali.mult(0.8);
  coh.mult(0.45);

  return new PVector[]{sep, ali, coh};
}

PVector cohesion()
{
  float neighborDist = 120;
  sum = new PVector(0, 0);
  int count = 0;
  for(Luca l: this.spec.all_in_species)
  {
    float d = PVector.dist(this.loc, l.loc);
    if(l != this && l.spec == this.spec && d < neighborDist)
    {
      sum.add(l.loc);
      count++;
    }
  }
  if(count > 0)
  {
    sum.div(count);
    return this.seek(sum);
  }
  else
  {
    return new PVector(0, 0);
  }
}

PVector align()
{
  float neighborDist = 80;

  sum = new PVector(0, 0);
  int count = 0;
  for(Luca l: this.spec.all_in_species)
  {
    float d = PVector.dist(this.loc, l.loc);
    if(l != this && l.spec == this.spec && d < neighborDist)
    {
      sum.add(l.vel);
      count++;
    }
  }
  if(count > 0)
  {
    sum.div(count);
    sum.normalize();
    sum.mult(this.top_speed);

    force = sum.sub(this.vel);
    force.limit(this.max_force*this.mass);
    return force;
  }
  else
  {
    return new PVector(0, 0);
  }
}

PVector wallForce()
{
  float margin = 100; // Distance from the edges of the screen

  force = new PVector(0, 0);

  int count = 0;

  if(this.loc.x > width - margin)
  {
    float forceStrength = map(this.loc.x, width - margin, width, 0, this.max_force*this.mass);
    force.add(new PVector(-forceStrength, 0));
    count++;
  }
  else if(this.loc.x < margin)
  {
    float forceStrength = map(this.loc.x, 0, margin, this.max_force*this.mass, 0);
    force.add(new PVector(forceStrength, 0));
    count++;
  }
  if(this.loc.y > height - margin)
  {
    float forceStrength = map(this.loc.y, height - margin, height, 0, this.max_force*this.mass);
    force.add(new PVector(0, -forceStrength));
    count++;
  }
  else if(this.loc.y < margin)
  {
    float forceStrength = map(this.loc.y, 0, margin, this.max_force*this.mass, 0);
    force.add(new PVector(0, forceStrength));
    count++;
  }
  if(count != 0)
  {
    force.div(count);
    force.limit(this.max_force * this.mass);
  }
  return force;
}

  PVector seekClosest()
  {
    float min_dist = Float.MAX_VALUE;
    Food closest = null;
    for(Food food: e.all_food)
    {
      if(food != null)
      {
        float dist = PVector.dist(this.loc, food.loc) / food.mass;
        if(dist < min_dist && !food.eaten() && this.cell_w > 2*food.mass)
        {
          min_dist = dist;
          closest = food;
        }
      }
    }
    this.closest_food = closest;
    return this.seek(this.closest_food);
  }

  PVector seek(Food food)
  {
    if(food != null)
    {
      force = PVector.sub(food.loc, this.loc);
      force.normalize();
      force.mult(this.top_speed);
      force.sub(this.vel);
      force.limit(this.max_force*this.mass);
      return force;
    }
    else
    {
      return null;
    }
  }
  
  PVector separate()
  {
    sum = new PVector();
    int count = 0;
    float desiredSeparation = this.cell_w * 2.8;

    for(Luca other : this.spec.all_in_species)
    {
      if(other != this)
      {
        PVector offset = PVector.sub(this.loc, other.loc);
        float distance = offset.mag();
        if(distance > 0 && distance < desiredSeparation)
        {
          offset.normalize();
          offset.div(distance);
          sum.add(offset);
          count++;
        }
      }
    }

    if(count > 0)
    {
      sum.div(count);
      sum.setMag(this.top_speed);
      sum.sub(this.vel);
      sum.limit(this.max_force * this.mass);
    }
    return sum;
  }

  // Keep cell bodies from passing through members of their own population.
  // Prey can still overlap predators while being caught and eaten.
  void resolveBodyOverlaps()
  {
    if(this instanceof Predator)
    {
      int thisIndex = all_predators.indexOf(this);
      for(int i = 0; i < all_predators.size(); i++)
      {
        Predator other = all_predators.get(i);
        if(other != this)
        {
          resolveBodyOverlap(other, thisIndex, i);
        }
      }
    }
    else
    {
      int thisIndex = all_prey.indexOf(this);
      for(int i = 0; i < all_prey.size(); i++)
      {
        Luca other = all_prey.get(i);
        if(other != this)
        {
          resolveBodyOverlap(other, thisIndex, i);
        }
      }
    }
  }

  void resolveBodyOverlap(Luca other, int thisIndex, int otherIndex)
  {
    float dx = this.loc.x - other.loc.x;
    float dy = this.loc.y - other.loc.y;
    float distanceSq = dx * dx + dy * dy;
    float minDistance = this.cell_w + other.cell_w;

    if(distanceSq >= minDistance * minDistance)
    {
      return;
    }

    float distance = sqrt(distanceSq);
    if(distance < 0.001)
    {
      float angle = (thisIndex * 2.39996f + otherIndex * 0.61803f) % TWO_PI;
      dx = cos(angle);
      dy = sin(angle);
    }
    else
    {
      dx /= distance;
      dy /= distance;
    }

    float correction = minDistance - distance + 0.1;
    this.loc.x += dx * correction;
    this.loc.y += dy * correction;

    // Remove only the velocity component pushing this cell into its neighbor.
    float inwardVelocity = this.vel.x * dx + this.vel.y * dy;
    if(inwardVelocity < 0)
    {
      this.vel.x -= dx * inwardVelocity;
      this.vel.y -= dy * inwardVelocity;
    }

    this.loc.x = constrain(this.loc.x, this.cell_w, width - this.cell_w);
    this.loc.y = constrain(this.loc.y, 50 + this.cell_w, height - this.cell_w);
  }


void drawLuca()
{
  stroke(0);

  if (!isPaused)
  {
    drawCellBody(this.cell_w);

    drawInternalOrganelles();
    // Add a lower-hemisphere shadow and soft membrane highlights so the
    // irregular cell reads as a rounded, glossy body.
    drawSurfaceLighting();
    drawExternalOrganelles();
  }

  // Position progress meters outside the animated edges
  float meterRadius = this.cell_w + 6;
  float meterDiameter = meterRadius * 2;

  noFill();
  strokeWeight(3);

  // Hunger progress meter (top half)
  stroke(0, 255, 0);
  float hungerAngle = map(this.hunger, 0, this.max_hunger, PI, 0);
  arc(this.loc.x, this.loc.y,
      meterDiameter, meterDiameter,
      -HALF_PI, -HALF_PI + hungerAngle);

  // Reproduction requires both stored energy and enough time between births.
  stroke(255, 210, 0);
  float energyProgress = constrain(this.stam / max(1.0, this.split_thresh), 0, 1);
  float cycleProgress = constrain(this.rep_prog / max(1.0, this.rep_rate), 0, 1);
  float reproductionProgress = min(energyProgress, cycleProgress);
  float reproductionAngle = reproductionProgress * PI;
  arc(this.loc.x, this.loc.y,
      meterDiameter, meterDiameter,
      HALF_PI, HALF_PI + reproductionAngle);

  // Reset drawing settings
  strokeWeight(1);
  stroke(0);
}

// Draw the same living, irregular cell body used by prey. A smaller radius
// lets predators keep their textured spikes visible around the outside.
void drawCellBody(float bodyRadius)
{
  drawCellBody(bodyRadius, 1.25);
}

// The optional edge wobble lets prey keep their animated membranes while
// predator centers stay smooth beneath their permanent spines.
void drawCellBody(float bodyRadius, float edgeWobble)
{
  color startColor = color(0);
  color endColor = this.spec == null ? this.col : this.spec.col;
  float amt = map(this.life_remaining, 0, this.lifespan, 0, 1);
  fill(lerpColor(startColor, endColor, amt));
  stroke(0);
  beginShape();
  for(float i = 0; i < TWO_PI; i += 0.2)
  {
    int index = int(degrees(i)) % 360;
    float x = sin_values[index] * bodyRadius;
    float y = cos_values[index] * bodyRadius;
    curveVertex(this.loc.x + x + random(-edgeWobble, edgeWobble),
                this.loc.y + y + random(-edgeWobble, edgeWobble));
  }
  endShape(CLOSE);
}

void drawSurfaceLighting()
{
  drawSurfaceLighting(1.0);
}

void drawSurfaceLighting(float radiusScale)
{
  float r = this.cell_w * radiusScale;

  noStroke();

  // Soft occlusion on the lower-right side gives the cell a rounded form.
  fill(0, 0, 0, 42);
  ellipse(this.loc.x + r * 0.16, this.loc.y + r * 0.27,
          r * 0.92, r * 0.64);

  // Broad, low-opacity reflection from an overhead light source.
  fill(255, 255, 255, 42);
  ellipse(this.loc.x - r * 0.19, this.loc.y - r * 0.23,
          r * 0.72, r * 0.40);

  // Small specular glint adds a wet, translucent surface cue.
  fill(255, 255, 255, 125);
  ellipse(this.loc.x - r * 0.27, this.loc.y - r * 0.31,
          r * 0.28, r * 0.16);

  stroke(0);
}

void drawInternalOrganelles()
{
  if(this.spec == null || this.spec.internalOrganelle == Species.NO_INTERNAL_ORGANELLE)
  {
    return;
  }

  pushStyle();
  noStroke();
  float r = this.cell_w;
  float seed = this.dna.genes[8] * TWO_PI;
  color speciesColor = this.spec.col;

  if(this.spec.internalOrganelle == Species.NUCLEUS)
  {
    float nucleusX = this.loc.x + cos(seed) * r * 0.10;
    float nucleusY = this.loc.y + sin(seed) * r * 0.10;
    fill(lerpColor(speciesColor, color(8, 12, 28), 0.62));
    ellipse(nucleusX, nucleusY, r * 0.66, r * 0.50);
    fill(lerpColor(speciesColor, color(255, 220, 150), 0.58));
    ellipse(nucleusX - r * 0.04, nucleusY - r * 0.02, r * 0.22, r * 0.22);
  }
  else if(this.spec.internalOrganelle == Species.VACUOLES)
  {
    for(int i = 0; i < 3; i++)
    {
      float angle = seed + i * TWO_PI / 3.0;
      float bubbleX = this.loc.x + cos(angle) * r * 0.36;
      float bubbleY = this.loc.y + sin(angle) * r * 0.36;
      fill(190, 235, 255, 150);
      ellipse(bubbleX, bubbleY, r * 0.30, r * 0.30);
      fill(255, 255, 255, 145);
      ellipse(bubbleX - r * 0.045, bubbleY - r * 0.055, r * 0.10, r * 0.07);
    }
  }
  else if(this.spec.internalOrganelle == Species.GRANULES)
  {
    fill(255, 225, 145, 220);
    for(int i = 0; i < 6; i++)
    {
      float angle = seed + i * 2.39996;
      float distance = r * (0.18 + 0.045 * (i % 3));
      float granuleX = this.loc.x + cos(angle) * distance;
      float granuleY = this.loc.y + sin(angle) * distance;
      ellipse(granuleX, granuleY, r * 0.13, r * 0.13);
    }
  }

  popStyle();
}

void drawExternalOrganelles()
{
  if(this.spec == null || this.spec.externalOrganelle == Species.NO_EXTERNAL_ORGANELLE)
  {
    return;
  }

  pushStyle();
  float r = this.cell_w;
  float seed = this.dna.genes[7] * TWO_PI;
  color speciesColor = this.spec.col;

  if(this.spec.externalOrganelle == Species.FLAGELLUM)
  {
    PVector heading = this.vel.copy();
    if(heading.magSq() == 0)
    {
      heading = PVector.fromAngle(seed);
    }
    heading.normalize();
    float trailX = -heading.x;
    float trailY = -heading.y;
    float startX = this.loc.x + trailX * r * 0.92;
    float startY = this.loc.y + trailY * r * 0.92;
    float sideX = -trailY;
    float sideY = trailX;

    // Drive the flagellum's beat from movement speed: a slow cell has a
    // gentle ripple, while a fast cell produces quicker, wider strokes.
    float maxCellSpeed = max(1.0, this.top_speed);
    float speedRatio = constrain(this.vel.mag() / maxCellSpeed, 0, 1);
    float wigglePhase = frameCount * (0.035 + speedRatio * 0.34)
                      + seed * TWO_PI;
    float nearBend = sin(wigglePhase) * r * (0.10 + speedRatio * 0.20);
    float farBend = sin(wigglePhase - 0.9) * r * (0.18 + speedRatio * 0.30);
    float tipBend = sin(wigglePhase - 1.8) * r * (0.08 + speedRatio * 0.17);

    noFill();
    stroke(speciesColor);
    strokeWeight(max(1.0, r * 0.07));
    bezier(startX, startY,
           startX + trailX * r * 0.42 + sideX * (nearBend + r * 0.06),
           startY + trailY * r * 0.42 + sideY * (nearBend + r * 0.06),
           startX + trailX * r * 0.96 + sideX * (farBend - r * 0.04),
           startY + trailY * r * 0.96 + sideY * (farBend - r * 0.04),
           startX + trailX * r * 1.55 + sideX * tipBend,
           startY + trailY * r * 1.55 + sideY * tipBend);
  }
  else if(this.spec.externalOrganelle == Species.CILIA)
  {
    stroke(speciesColor);
    strokeWeight(max(1.0, r * 0.045));
    for(int i = 0; i < 12; i++)
    {
      float angle = seed + i * TWO_PI / 12.0;
      float innerX = this.loc.x + cos(angle) * r * 0.96;
      float innerY = this.loc.y + sin(angle) * r * 0.96;
      float outerX = this.loc.x + cos(angle) * r * 1.22;
      float outerY = this.loc.y + sin(angle) * r * 1.22;
      line(innerX, innerY, outerX, outerY);
    }
  }
  else if(this.spec.externalOrganelle == Species.SPINES)
  {
    noStroke();
    fill(speciesColor);
    for(int i = 0; i < 9; i++)
    {
      float angle = seed + i * TWO_PI / 9.0;
      float cosAngle = cos(angle);
      float sinAngle = sin(angle);
      float baseX = this.loc.x + cosAngle * r * 0.88;
      float baseY = this.loc.y + sinAngle * r * 0.88;
      float tipX = this.loc.x + cosAngle * r * 1.28;
      float tipY = this.loc.y + sinAngle * r * 1.28;
      float sideX = -sinAngle * r * 0.11;
      float sideY = cosAngle * r * 0.11;
      triangle(tipX, tipY,
               baseX + sideX, baseY + sideY,
               baseX - sideX, baseY - sideY);
    }
  }
  else if(this.spec.externalOrganelle == Species.CAPSULE)
  {
    noFill();
    stroke(speciesColor, 165);
    strokeWeight(max(1.2, r * 0.08));
    ellipse(this.loc.x, this.loc.y, r * 2.34, r * 2.34);
    stroke(255, 255, 255, 80);
    strokeWeight(max(1.0, r * 0.035));
    arc(this.loc.x - r * 0.04, this.loc.y - r * 0.04,
        r * 2.22, r * 2.22, PI * 1.05, PI * 1.72);
  }

  popStyle();
}

  /*
  // The switch-case for mutations
  void mutate(String mutation)
  {
    if (this.spec.mut_rate > rand)
    {
      float rand;
      switch(mutation)
      {
      case "canmove":
        this.can_move = true;
        break;
      case "size":
        rand = random(-20, 20);
        this.size += rand;
        this.mass += rand*.05;
        break;
      case "max_stam":
        rand = random(-40, 40);
        this.max_stam += rand;
        break;
      case "rep_rate":
        rand = random(-10, 10);
        this.rep_rate += rand;
        break;
      case "can_seek":
        this.can_seek = true;
        break;
      default:
        println("ERROR: Check the mutate parameter");
      }
    }
  }

  void mutate()
  {
    this.mutate("size");
    if(!this.can_seek && random(1) <= this.mut_rate)
    {
      this.mutate("can_seek");
    }
  }
  */

  // Method to detect if a luca is making contact with another luca
  // Returns the luca it is making contact with
  Luca detectContact()
  {
    ArrayList<Luca> temp = new ArrayList<Luca>();
    if(this instanceof Predator)
    {
      temp = (ArrayList<Luca>)all_predators.clone();
    }
    else
    {
      int i = (int)(this.loc.x / grid_cell_size);
      int j = (int)(this.loc.y / grid_cell_size);
      // Apply forces only to Luca objects in the same cell
      i = constrain(i, 0, grid.length - 1);
      j = constrain(j, 0, grid[0].length - 1);

      temp = grid[i][j];
    }
    // For every luca
    for(Luca l: temp)
    {
      // If it is not the luca we're checking
      if(!this.equals(l))
      {
        
        // Calculate the distance between the lucas
        float distance = dist(this.loc.x, this.loc.y, l.loc.x, l.loc.y);
        // If they are touching
        if(distance < (this.cell_w + l.cell_w + 1))
        {
          // If not already on the contacts list
          if(!this.contacts.contains(l))
          {
            // Add it to the contacts list
            this.contacts.add(l);
          }
          // Return the luca it is touching
          return l;
        }
        // If they are not touching
        else
        {
          // If the other luca is on the contacts list
          if(this.contacts.contains(l))
          {
            //println(this.id + " is no longer touching " + i);
            // Remove it from the contacts list
            this.contacts.remove(l);
          }
        }
      }
    }
    // If no contacts are found, return null
    return null;
  }
  /*
  // Method to view all lucas a luca is contacting
  void viewContacts()
  {
    // For each luca being contacted
    for(int i = 0; i < this.contacts.size(); i++)
    {
      // Display the luca
      println("Luca # " + all.indexOf(this) + ": Contact with " + all.indexOf(this.contacts.get(i)));
    }
  }
  */
  // Spawns a cell in the center of the environment
  void spawn()
  {
    // Set new Luca's x and y values, and their PVector location
    this.loc = new PVector(width - 100, height - 100);
    // Add this Luca to the static ArrayList
    all.add(this);
    
    // If this is the first Luca spawned
    /*
    if (num_species == 0)
    {
      // Increment number of species
      num_species++;
    }
    */
  }

  // Spawn luca on top of another luca
  Luca spawn(Luca l)
  {
    Luca l2 = null;
    if(l instanceof Predator)
    {
      l2 = new Predator(l.loc.x, l.loc.y, (Predator)l);
    }
    else
    {
      l2 = new Luca(l.loc.x, l.loc.y, l);
    }
    
    return l2;
  }

  // Split one Luca into two
  Luca split()
  {
    this.stam *= random(0, .1);
    this.hunger += random(15, 25);
    this.rep_prog = random(0, 3);
    //this.life_remaining -= 5;
    // Spawn new luca on top of original
    Luca l2 = this.spawn(this);
    l2.stam = 0;
    // If the luca's fitness is higher than a random value

    l2.loc = new PVector(this.loc.x, this.loc.y);

    // Set child and parent
    if(this.children != null)
    {
      l2.parent = this;
      this.children.add(l2);
    }

    l2.spec = this.spec;
    
    /*
    // Set split direction of new Luca
    l2.split_dir = this.split_dir.mult(-1).normalize().mult(this.split_speed);
    
    this.acc = this.split_dir;
    l2.acc = l2.split_dir;
    */
    
    return l2;
  }

  boolean eaten()
  {
    if(!(this instanceof Predator))
    {
      for(Luca pred: all_predators)
      {
        if(PVector.dist(this.loc, pred.loc) <= pred.cell_w)
        {
          pred.hunger -= this.cell_w;
          pred.stam += this.cell_w;
          ((Predator)pred).prey_eaten++;
          // Limit hunger to zero
          pred.hunger = constrain(pred.hunger, 0, pred.max_hunger);
          return true;
        }
      }
    }
    return false;
  }
  
    // Check if a luca touches an edge
  void checkEdges()
  {
    if(this.loc.x > width)
    {
      this.loc.x = width;
      this.vel.x *= 0;
      //this.acc.x *= 0;
    }
    else if(this.loc.x < 0)
    {
      this.loc.x = 0;
      this.vel.x *= 0;
      //this.acc.x *= 0;
    }
    if(this.loc.y > height)
    {
      this.loc.y = height;
      this.vel.y *= 0;
      //this.acc.y *= 0;
    }
    else if(this.loc.y < 50)
    {
      this.loc.y = 50;
      this.vel.y *= 0;
      //this.acc.y *= 0;
    }
  }

/*
  void arrive(PVector target)
  {
    // Desired velocity
    force = PVector.sub(target, this.loc);

    // Distance is the magnitude of the velocity vector
    float distance = force.magSq();
    // Normalize between 0 and 1
    force.normalize();

    // If closer than 20 pixels
    if (distance < 400)
    {
      // Set magnitude of desired velocity vector according to how close it is
      float m = map(distance, 0, 20, 0, this.top_speed);
      force.mult(m);
    } 
    else
    {
      // Otherwise maintain velocity
      force.mult(this.max_force);
    }
    // Steering = desired_velocity - velocity
    force.sub(this.vel);
    // 1 = max force. May change
    // Play with this value
    //*************************************
    force.limit(this.max_force * this.mass);
    // Apply force
    this.applyForce(force);
  }
  */

  /*
  // Set luca's destination
   public void setDest(PVector l, PVector v)
   {
   this.dest = PVector.add(l, v);
   }
   */

  // Apply force to luca
  void applyForce(PVector f)
  {
    f = f.div(this.mass);
    this.acc.add(f);
  }

/*
  // Set the distance a Luca travels, based on its stamina
  void setDist(PVector point)
  {
    // If the destination is not set
    if (this.dest == null)
    {
      // Set it to the desgnated point
      this.dest = point;
    }
    // If the destination is set and the distance between the point
    // and the original location is less than the Luca's stamina
    else if (PVector.dist(orig_loc, point) > this.stam)
    {
      // Create a new vector with the same direction as the current destination0
      PVector new_dest = PVector.sub(this.dest, orig_loc);
      // Set the magnitude of the new vector to the stamina
      new_dest.setMag(this.stam);
      // new destination vector
      this.dest = PVector.add(orig_loc, new_dest);
    }
  }
*/
/*
  void moveDir(PVector d)
  {
    // Normalize and scale the vector
    d.normalize();
    d.mult(this.max_force);

    // Set direction of acceleration
    this.dir = d;
    this.acc = this.dir;
  }

  void setDest(PVector point)
  {
    if (this.dest != this.loc)
    {
      this.dest = point;
    }
  }
  
  void moveRandom()
  {
    if(this.contacts.size() == 0)
    {
      // If the luca has no destination or is at its destination
      if(this.dest == null || PVector.dist(this.dest, this.loc) < 1)
      {
        // Set a new destination
        this.setDest(new PVector(random(width), random(height)));
      }
      this.move(this.dest);
    }
  }
  
  // Move luca to specified location
  void move(PVector point)
  {

    this.setDest(point);

    if (this.dest != null && !this.dest.equals(this.loc))
    {
      this.dir = PVector.sub(this.dest, this.loc);
      this.moveDir(this.dir);

      this.loc = new PVector(this.loc.x, this.loc.y);
      this.arrive(this.dest);

      this.move();
    }

*/
    /*
    // If not set...
     if(orig_loc == null || PVector.dist(orig_loc, this.loc) < 1)
     {
     // Set original location
     orig_loc = this.loc.copy();
     }
     if(this.dest == null)
     {
     this.setDest(point, this.vel);
     }
     
     // Set destination
     this.setDist(point);
     
     //this.setDest(point, this.vel);
     // If the luca hasn't reached its destination
     //if(this.dest != this.loc)
     // {
     
     this.moveDir();
     
     // Update location and initiate movement
     this.loc = new PVector(this.loc.x, this.loc.y);
     //this.move();
     
     this.setSpeed();
     
     this.arrive(point);
     
     */

    /*
      // Stop luca at its destination
     if(PVector.dist(this.loc, this.dest) <=8)
     {
     this.acc.mult(0);
     this.loc = point;
     this.dest = null;
     //this.vel = new PVector(0, 0);
     return;
     }
     */
    // }
    // Initiate motion
    //this.move();
  //}

  // Inititate motion
  void move()
  {
    this.acc.limit(max_force * mass);
    force = PVector.add(this.vel, this.acc);
    this.vel = PVector.lerp(this.vel, force, 0.10);
    this.vel.limit(this.top_speed);
    this.loc.add(this.vel);
    this.acc.mult(0);
  }
/*
  void setSpeed()
  {
    this.acc.normalize();
    this.acc.mult(this.max_force);
  }

  // Set direction of acceleration
  void moveDir(PVector dest, PVector loc)
  {
    if (this.dest != null)
    {
      force = PVector.sub(this.dest, this.loc);
    }
    this.dir = force;
    this.acc = dir;
*/
    /*
    
     // Set the direction of acceleration
     this.dir = d;
     this.acc = this.dir;
     */
  //}
  /*
  void moveDir()
  {
    this.moveDir(this.dest, this.loc);
  }

  // Move in a specified direction
  void move(float degrees)
  {
    
    float radians = degrees * PI/180;
    this.dir = PVector.fromAngle(radians);

    // Set direction
    this.moveDir();
    this.setSpeed();
    // If the luca hasn't reached its destination
    if (this.dest != this.loc)
    {
      
      // Initiate motion
      this.move();
    }
  }

  // Move a specified luca in a specified direction
  void move(float degrees, Luca l)
  {
    float radians = degrees * PI/180;
    this.dir = PVector.fromAngle(radians);
    // Set direction
    l.moveDir();
    if (l.dest != l.loc)
    {
      // Intitiate motion
      l.move();
      drawBack();
    }
  }
  */

  /*
  public static Luca getLast()
   {
   return Luca.all.get(Luca.all.size()-1);
   }
   */
  /*
  public static void viewAll()
   {
   for(int i = 0; i<Luca.all.size(); i++)
   {
   
   println(Luca.all.get(i));
   }
   }
   */

 /* String toString()
  {
    String str = "Luca number: " + t + "\n";
    return str;
  }
  */
}
