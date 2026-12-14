ArrayList<Luca> all_prey = new ArrayList<Luca>();
ArrayList<Predator> all_predators = new ArrayList<Predator>();

class Predator extends Luca
{
    
    Luca closest_prey;
    int prey_eaten;
    float seek_prey_force;
    float seek_food_force;

    Predator()
    {
        super();

        // PLAY WITH TOP SPEED NEXT!!!!!!!
        // Then read the textbook 
        // Adjust UML and Components
        
        Luca closest_prey = null;
        this.top_speed = map(dna.genes[0], 0, 1, 7.5, 10.5);
        this.cell_w = map(dna.genes[1], 0, 1, 20, 26);
        this.rep_rate = map(dna.genes[2], 0, 1, 95, 140);
        this.lifespan = map(dna.genes[3], 0, 1, 1000, 1400);
        this.max_hunger = map(dna.genes[4], 0, 1, 220, 320);
        this.mut_rate = map(dna.genes[5], 0, 1, 0.02, 0.05);
        this.split_thresh = map(dna.genes[6], 0, 1, 180, 230);
        this.seek_prey_force = map(dna.genes[7], 0, 1, 11, 16);
        this.seek_food_force = map(dna.genes[8], 0, 1, 0.6, 1.2);
        this.sense_range = map(dna.genes[8], 0, 1, 300, 450);
        this.flock_force = map(dna.genes[9], 0, 1, 0.5, 0.8);
        this.life_remaining = this.lifespan + 100;
        all_predators.add(this);
        if(this.equals(all_predators.get(0)))
        {
            this.stam = this.split_thresh - 5;
        }
        this.hunger = 0;
        this.prey_eaten = 0;
        this.rep_prog = rep_rate - 5;
    }
    Predator(float x, float y, Predator parent)
    {
        super(x, y, parent);
        this.stam = 0;
        rep_prog = random(0, 2);
        float offset = 0.1f;
        this.top_speed = map(dna.genes[0], 0, 1, parent.top_speed * (1 - offset), parent.top_speed * (1 + offset));
        this.cell_w = map(dna.genes[1], 0, 1, parent.cell_w * (1 - .75*offset), parent.cell_w * (1 + .75*offset));
        this.cell_w = constrain(this.cell_w, 12, 35);
        this.rep_rate = map(dna.genes[2], 0, 1, parent.rep_rate * (1 - offset), parent.rep_rate * (1 + offset));
        this.lifespan = map(dna.genes[3], 0, 1, parent.lifespan * (1 - offset), parent.lifespan * (1 + offset));
        this.life_remaining = this.lifespan;
        this.max_hunger = map(dna.genes[4], 0, 1, parent.max_hunger * (1 - offset), parent.max_hunger * (1 + offset));
        this.mut_rate = map(dna.genes[5], 0, 1, 0.02, 0.05);
        this.split_thresh = map(dna.genes[6], 0, 1, parent.split_thresh * (1 - offset), parent.split_thresh * (1 + offset));
        this.sense_range = map(dna.genes[8], 0, 1, 300, 450);
        this.flock_force = map(dna.genes[9], 0, 1, 0.5, 0.8);
        this.seek_prey_force = map(dna.genes[7], 0, 1, parent.seek_prey_force * (1 - .1*offset), parent.seek_prey_force * (1 + .1*offset));
        this.seek_food_force = map(dna.genes[8], 0, 1, parent.seek_food_force * (1 - .1*offset), parent.seek_food_force * (1 + .1*offset));
        all_predators.add(this);
    }

    @Override
    void fitness()
    {
        this.fitness += pow((this.prey_eaten), 2);
        this.fitness += pow((.05*this.food_eaten), 2);
        this.fitness += pow(this.children.size(), 2);
    }
    
    void drawLuca() {
    noStroke();
    noFill();
    beginShape();
    // Calculate the color based on the life_remaining
    color startColor = color(255, 0, 0); // Red color
    color endColor = color(pred_img.pixels[0]); // Original color of the image
    float amt = map(this.life_remaining, -200, this.lifespan, 1, 0);
    color interpColor = lerpColor(startColor, endColor, amt);
    tint(interpColor); // Apply the color tint to the image
    texture(pred_img);
    if(!isPaused) 
    {
        for (float i = 0; i < TWO_PI; i = i + 0.2) 
        {
            int index = int(degrees(i)) % 360;
            // Create edge of circle using sine and cosine
            float x1 = sin_values[index] * this.cell_w;
            float y1 = cos_values[index] * this.cell_w;

            // Map the relative position of the vertex within the shape to the exact range of the image dimensions
            float u = map(x1, -1.2*this.cell_w, 1.2*this.cell_w, 0, pred_img.width);
            float v = map(y1, -1.2*this.cell_w, 1.2*this.cell_w, 0, pred_img.height); 

            // Add the offset to the edge coordinates
            x1 += this.loc.x;
            y1 += this.loc.y;

            // Create a curved line between the vertices
            vertex(x1, y1, u, v);
        }
    }
    endShape(CLOSE);
    noTint(); // Remove the tint for other drawings

    if(!isPaused)
    {
        // Cover the center of the predator texture with the same living
        // cell body used by prey, leaving the image's outer spikes exposed.
        drawCellBody(this.cell_w * 0.68f, 0);
        drawSurfaceLighting(0.68f);

        // Species-specific organelles are drawn above the shared cell body.
        drawInternalOrganelles();
        drawExternalOrganelles();
        drawPredatorMarkings();
    }

        // Draw a circular progress bar for the hunger level
    stroke(0, 255, 0); // Red color for the progress bar
    strokeWeight(4); // Make the progress bar a bit thicker
    noFill(); // No fill for the progress bar
    float hungerAngle = map(this.hunger, 0, this.max_hunger, PI, 0); // Map the hunger level to an angle
    arc(this.loc.x, this.loc.y, this.cell_w * 2, this.cell_w * 2, -HALF_PI, -HALF_PI + hungerAngle); // Draw the progress bar
    strokeWeight(4); // Reset the stroke weight
    stroke(0); // Reset the stroke color

    // Draw a circular progress bar for the stamina level
    stroke(255, 210, 0); // Blue color for the progress bar
    float energyProgress = constrain(this.stam / max(1.0, this.split_thresh), 0, 1);
    float cycleProgress = constrain(this.rep_prog / max(1.0, this.rep_rate), 0, 1);
    float reproductionProgress = min(energyProgress, cycleProgress);
    float reproductionAngle = reproductionProgress * PI;
    arc(this.loc.x, this.loc.y, this.cell_w * 2, this.cell_w * 2,
        HALF_PI, HALF_PI + reproductionAngle);

    strokeWeight(1); // Reset the stroke weight
    stroke(0); // Reset the stroke color
    //stroke(this.spec.col);
    //ellipse(0,0,radius*2,radius*2);
}

    void drawPredatorMarkings()
    {
        float coreRadius = this.cell_w * 0.68f;
        float heading = this.vel.magSq() > 0.01
            ? this.vel.heading() : 0;

        pushStyle();
        // A warm double rim reads as a predator warning mark while the
        // species-colored cell center and outer spikes stay visible.
        noFill();
        stroke(95, 18, 24, 220);
        strokeWeight(max(2.0, this.cell_w * 0.11));
        ellipse(this.loc.x, this.loc.y,
                coreRadius * 2.12, coreRadius * 2.12);
        stroke(255, 92, 44, 230);
        strokeWeight(max(1.0, this.cell_w * 0.045));
        ellipse(this.loc.x, this.loc.y,
                coreRadius * 1.96, coreRadius * 1.96);

        // Face the fangs toward the direction of travel so predators are
        // recognizable even when their species colors differ from red.
        pushMatrix();
        translate(this.loc.x, this.loc.y);
        rotate(heading);
        noStroke();
        fill(56, 8, 18, 235);
        ellipse(coreRadius * 0.30, 0,
                coreRadius * 0.52, coreRadius * 0.38);
        fill(255, 226, 194);
        triangle(coreRadius * 0.22, -coreRadius * 0.13,
                 coreRadius * 0.45, -coreRadius * 0.10,
                 coreRadius * 0.33,  coreRadius * 0.08);
        triangle(coreRadius * 0.22,  coreRadius * 0.13,
                 coreRadius * 0.45,  coreRadius * 0.10,
                 coreRadius * 0.33, -coreRadius * 0.08);
        fill(255, 74, 54);
        ellipse(coreRadius * 0.02, -coreRadius * 0.24,
                coreRadius * 0.15, coreRadius * 0.15);
        ellipse(coreRadius * 0.02,  coreRadius * 0.24,
                coreRadius * 0.15, coreRadius * 0.15);
        popMatrix();
        popStyle();
    }

    PVector repel(Luca l)
    {
        PVector away = PVector.sub(l.loc, this.loc);
        float distance = away.mag();
        float range = max(5, l.sense_range);
        if(distance == 0 || distance >= range)
        {
            return new PVector(0, 0);
        }

        float closeRange = this.cell_w + l.cell_w + 35;
        float urgency = map(constrain(distance, closeRange, range), closeRange, range, 1, 0);
        away.normalize();
        away.mult(this.max_force * this.mass * urgency);
        return away;
    }

    @Override
      // Method to detect if a luca is making contact with another luca
  // Returns the luca it is making contact with
  Luca detectContact()
  {
    // For every luca
    for(int i = 0; i < all_predators.size(); i++)
    {
      // If it is not the luca we're checking
      if(!this.equals(all_predators.get(i)))
      {
        
        // Calculate the distance between the lucas
        float distance = dist(this.loc.x, this.loc.y, all_predators.get(i).loc.x, all_predators.get(i).loc.y);
        // If they are touching
        if(distance < (this.cell_w + all_predators.get(i).cell_w + 1))
        {
          // If not already on the contacts list
          if(!this.contacts.contains(all_predators.get(i)))
          {
            // Add it to the contacts list
            this.contacts.add(all_predators.get(i));
          }
          // Return the luca it is touching
          return all_predators.get(i);
        }
        // If they are not touching
        else
        {
          // If the other luca is on the contacts list
          if(this.contacts.contains(all_predators.get(i)))
          {
            //println(this.id + " is no longer touching " + i);
            // Remove it from the contacts list
            this.contacts.remove(all_predators.get(i));
          }
        }
      }
    }
    // If no contacts are found, return null
    return null;
  }

    @Override
    void applyBehaviors()
    {
        if(this.spec != null && this.spec.flockingEnabled)
        {
            this.applyFlockingBehaviors();
        }

        // Separate
        force = this.separate();
        // If the predators are touching
        if(this.contacts.size() > 0)
        {
            force.mult(1.2);
            this.applyForce(force);
        }

        //println(can_seek);
        // Seek prey
        force = this.seekClosestPrey();
        //println("SEEK FORC: " + seekForce);
        if(force != null /*&& this.can_seek*/ && force.magSq() > 0)
        {
            //seekForce.setMag(50000);
            force.mult(this.seek_prey_force);
            //seekForce.limit(25*this.top_speed);
            this.applyForce(force);
        }
        else
        {
            println("Wandering");
        }
        // Seek food
        force = this.seekClosest();
        if(force != null /*&& this.can_seek*/ && force.magSq() > 0)
        {
            //seekForce.setMag(50000);
            force.mult(this.seek_food_force);
            //seekForce.limit(15*this.top_speed);
            this.applyForce(force);
        }
        else
        {
            println("No food to seek.");
        }
    }

    @Override
    PVector separate()
    {
        sum = new PVector();
        int count = 0;
        
        // For each contact
        if(this.contacts.size() > 0)
        {
            for(int i = 0; i < this.contacts.size(); i++)
            {
                if((this.contacts.get(i) instanceof Predator))
                {

                    // Get the vector between the two lucas
                    force = PVector.sub(this.loc, this.contacts.get(i).loc);
                    
                    force.normalize();
                    //pull.mult(all.get(i).top_speed);
                    
                    float dist = PVector.dist(this.loc, this.contacts.get(i).loc);
                    
                    float force_mag = map(dist, 0, 20, 0, 3);
                    force.mult(force_mag);
                    /*if(dist > 0 && dist < (all.get(i).cell_w + all.get(i).contacts.get(n).cell_w))
                    {
                    pull.div(dist);
                    }
                    */
                    
                    sum.add(force);
                    count++;
                    
                }
                else
                {
                    continue;
                }
            }
            sum.div(count);
            sum.setMag(this.top_speed);
            //sum.limit(this.top_speed);
            sum.sub(this.vel);
            //steer.mult(.5);
            sum.limit(this.max_force * this.mass);
        }
        return sum;   
    }

    PVector seekClosestPrey()
    {
        float min_dist = Float.MAX_VALUE;
        Luca closest = null;
        for(Luca prey: all_prey)
        {
            if(prey != null)
            {
                float dist = PVector.dist(this.loc, prey.loc) / prey.cell_w;
                if(dist < min_dist && !prey.eaten())
                {
                    min_dist = dist;
                    closest = prey;
                }
            }
        }
        this.closest_prey = closest;
        return this.seek(this.closest_prey);
    }

    PVector seek(Luca prey)
    {
        if(prey != null)
        {
            PVector desired = PVector.sub(prey.loc, this.loc);
            desired.normalize();
            desired.mult(this.top_speed);
            PVector steer = PVector.sub(desired, this.vel);
            steer.limit(this.max_force * this.mass);
            return steer;
        }
        else
        {
            return null;
        }
    }
}
