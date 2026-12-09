static int num_species = 0;
long restStartTime = 0;
boolean resting = false;

color new_spec_col;

class Species
{
  static final int NO_INTERNAL_ORGANELLE = 0;
  static final int NUCLEUS = 1;
  static final int VACUOLES = 2;
  static final int GRANULES = 3;

  static final int NO_EXTERNAL_ORGANELLE = 0;
  static final int FLAGELLUM = 1;
  static final int CILIA = 2;
  static final int SPINES = 3;
  static final int CAPSULE = 4;

  static final float VISUAL_MUTATION_CHANCE = 0.55;
  static final float FLOCKING_MUTATION_CHANCE = 0.20;
  static final int SPECIATION_COOLDOWN_FRAMES = 1800;

  color col;
  int internalOrganelle;
  int externalOrganelle;
  boolean flockingEnabled;
  int speciationCooldown;
  //String diet;
  float width_avg;
  float rep_rate_avg;
  float top_speed_avg;
  float max_hunger_avg;
  float split_thresh_avg;
  float lifespan_avg;
  float mut_rate_avg;

  float width_var;
  float rep_rate_var;
  float top_speed_var;
  float max_hunger_var;
  float split_thresh_var;
  float lifespan_var;
  float mut_rate_var;
  //String movement = null;
  //boolean gene_flow = false;
  
  //float mut_rate = .2;
  
  ArrayList<Luca> all_in_species;

  boolean speciate = false;

  float sq_of_width_avg;
  float sq_of_rep_rate_avg;
  float sq_of_top_speed_avg;
  float sq_of_max_hunger_avg;
  float sq_of_split_thresh_avg;
  float sq_of_lifespan_avg;
  float sq_of_mut_rate_avg;
  

  Species()
  {
    this.col= color(random(255), random(255), random(255));
    new_spec_col = col;
    this.internalOrganelle = (int)random(0, GRANULES + 1);
    this.externalOrganelle = (int)random(0, CAPSULE + 1);
    this.flockingEnabled = random(1) < 0.5;
    this.all_in_species = new ArrayList<Luca>();
    //this.diet = "Filter";
    this.width_avg = 0;
    this.rep_rate_avg = 0;
    this.top_speed_avg = 0;
    this.lifespan_avg = 0;
    this.max_hunger_avg = 0;
    this.split_thresh_avg = 0;
    this.mut_rate_avg = 0;
    //this.gene_flow = false;
    
    // Create initial luca
    Luca luca = new Luca();
    luca.spec = this;
    this.all_in_species.add(luca);
    // Spawn first luca
    luca.spawn();

  }

  Species(int n)
  {
    this.col= color(random(255), random(255), random(255));
    new_spec_col = col;
    this.internalOrganelle = NO_INTERNAL_ORGANELLE;
    this.externalOrganelle = NO_EXTERNAL_ORGANELLE;
    this.flockingEnabled = random(1) < 0.5;
    //this.diet = "Filter";
    this.width_avg = 10;
    this.rep_rate_avg = 5;
    this.top_speed_avg = .8;
    this.lifespan_avg = 15;
    this.max_hunger_avg = 50;
    this.split_thresh_avg = 25;
    this.mut_rate_avg = .2;
    this.all_in_species = new ArrayList<Luca>();
    // Create initial luca
    Luca predator = new Predator();
    predator.spec = this;
    this.all_in_species.add(predator);
    // Spawn first luca
    predator.spawn();
    predator.loc = new PVector(100, 100);
  }
  
  Species(Luca l)
  {
    this.col= color(random(255), random(255), random(255));
    new_spec_col = col;
    this.all_in_species = new ArrayList<Luca>();

    // Visual traits are inherited, then may change independently of survival
    // or reproduction. A speciation event changes at most one organelle type.
    this.internalOrganelle = l.spec == null
      ? NO_INTERNAL_ORGANELLE : l.spec.internalOrganelle;
    this.externalOrganelle = l.spec == null
      ? NO_EXTERNAL_ORGANELLE : l.spec.externalOrganelle;
    this.flockingEnabled = l.spec != null && l.spec.flockingEnabled;

    if(random(1) < FLOCKING_MUTATION_CHANCE)
    {
      this.flockingEnabled = !this.flockingEnabled;
    }

    if(random(1) < VISUAL_MUTATION_CHANCE)
    {
      if(random(1) < 0.5)
      {
        this.internalOrganelle = differentVisualTrait(this.internalOrganelle, GRANULES + 1);
      }
      else
      {
        this.externalOrganelle = differentVisualTrait(this.externalOrganelle, CAPSULE + 1);
      }
    }

    // Start the new species with a mutated offspring of the parent Luca.
    Luca l2 = l.spawn(l);
    l2.spec = this;
    l2.col = this.col;
    this.all_in_species.add(l2);
    all.add(l2);

    println("Species created from Luca");
  }

  int differentVisualTrait(int currentTrait, int traitCount)
  {
    int newTrait = (int)random(traitCount - 1);
    if(newTrait >= currentTrait)
    {
      newTrait++;
    }
    return newTrait;
  }

  void run()
  {
    if(this.speciationCooldown > 0)
    {
      this.speciationCooldown--;
    }

    ArrayList<Luca> new_lucas = new ArrayList<Luca>();
    // First loop: Update state of all Luca instances
    for(Luca l : this.all_in_species)
    {
      l.fitness();

      // Detect contact constantly
      l.detectContact();
      l.checkEdges();

      l.life_remaining--;
      l.hunger += .5;
      l.hunger = constrain(l.hunger, 0, l.max_hunger);
      l.rep_prog++;
      //l.timex += .01;
      //l.timey += .01;

      l.fric = l.vel.copy().normalize().mult(-1).mult(l.fricMag);
      l.applyForce(l.fric);

      PVector gravity = new PVector(0, 0, -0.1*l.mass);
      //l.applyForce(gravity);
      // Move to its destination

      // Increase stamina constantly
      //l.stam++;
      l.stam = constrain(l.stam, 0.0, l.split_thresh);
      
      int limit = luca_limit;
      ArrayList<Luca> temp = all_prey;
      // If the luca is a predator
      if(l instanceof Predator)
      {
        limit = pred_limit;
        temp = new ArrayList<Luca>(all_predators);
      }
      // If there are less lucas than the limit
      if(temp.size() < limit && l.stam >= l.split_thresh && l.rep_prog >= l.rep_rate)
      {
        Luca new_luca;
        // Replicate
        if(l instanceof Predator)
        {
          new_luca = (Predator)l.split();
          new_luca.stam = 0;
          new_luca.rep_prog = 0;
        }
        else
        {
          new_luca = l.split();
        }
        new_lucas.add(new_luca);
        l.rep_prog = 0;
        l.stam = random(0, 2);
      }
    }
    if(new_lucas.size() > 0)
    {
      for(Luca l : new_lucas)
      {
        all.add(l);
        this.all_in_species.add(l);
      }
    }
    
    for(Luca l : this.all_in_species)
    {
      if(true)
      //if(l.stam > 0 && !resting)
      {
        if(l instanceof Predator)
        {
          ((Predator)l).applyBehaviors();
          //print(((Predator)l).closest_prey);
        }
        else
        {
          l.applyBehaviors();
        }
      }
      else
      {
        if(!resting)
        {
          resting = true;
          restStartTime = millis();
        }
        else if(millis() - restStartTime > 10000)
        {
          resting = false;
        }
        else
        {
          l.vel = new PVector(0, 0);
        }
      }
      /*
      // If there is no contact
      if(l.contacts.size() == 0)
      {
        // If the luca has no destination or is at its destination
        if(l.dest == null || PVector.dist(l.dest, l.loc) < 1)
        {
          // Set a new destination
          l.setDest(new PVector(random(width), random(height)));
        }
      }
      */
      l.move();
      l.resolveBodyOverlaps();
      //all.get(i).move();
      // Display the luca
      if(l != null)
      {
        l.drawLuca();
      }
    }

    // Second loop: Check if any Luca instances should be removed
    Iterator<Luca> it = all_in_species.iterator();
    while(it.hasNext())
    {
      Luca l = it.next();
      if(l.hunger >= l.max_hunger || l.life_remaining <= 0 || (!(l instanceof Predator) && l.eaten()))
      {
        it.remove();
        if(l instanceof Predator)
        {
          all_predators.remove(l);
        }
        else
        {
          all_prey.remove(l);
        }
        all.remove(l);
        l = null;
      }
    }
  }
  Species speciate(Luca l)
  {
    println("Speciating from Luca");
    Species s = new Species(l);
    return s;
  }
}
