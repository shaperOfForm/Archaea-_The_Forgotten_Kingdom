class NeuralCohortStats
{
  int births = 0;
  int deaths = 0;
  int starvationDeaths = 0;
  int predatorDeaths = 0;
  int lifespanDeaths = 0;
  long foodEvents = 0;
  long completedLifespanFrames = 0;
}

class NeuralStats
{
  NeuralCohortStats withBrain = new NeuralCohortStats();
  NeuralCohortStats withoutBrain = new NeuralCohortStats();
  Table samples = createSampleTable();
  int simulationFrames = 0;
  int sampleInterval = 60;

  Table createSampleTable()
  {
    Table table = new Table();
    table.addColumn("simulation_frame");
    table.addColumn("neural_active");
    table.addColumn("neural_births");
    table.addColumn("neural_deaths");
    table.addColumn("neural_starvation_deaths");
    table.addColumn("neural_predator_deaths");
    table.addColumn("neural_lifespan_deaths");
    table.addColumn("neural_food_events");
    table.addColumn("neural_mean_food_per_birth");
    table.addColumn("neural_mean_completed_lifespan_frames");
    table.addColumn("non_neural_active");
    table.addColumn("non_neural_births");
    table.addColumn("non_neural_deaths");
    table.addColumn("non_neural_starvation_deaths");
    table.addColumn("non_neural_predator_deaths");
    table.addColumn("non_neural_lifespan_deaths");
    table.addColumn("non_neural_food_events");
    table.addColumn("non_neural_mean_food_per_birth");
    table.addColumn("non_neural_mean_completed_lifespan_frames");
    return table;
  }

  void reset()
  {
    withBrain = new NeuralCohortStats();
    withoutBrain = new NeuralCohortStats();
    samples = createSampleTable();
    simulationFrames = 0;
  }

  boolean belongsToNeuralCohort(Luca cell)
  {
    return cell != null && !(cell instanceof Predator)
      && cell.brain != null && cell.spec != null
      && cell.spec.internalOrganelle == Species.NUCLEUS;
  }

  NeuralCohortStats cohortFor(Luca cell)
  {
    return belongsToNeuralCohort(cell) ? withBrain : withoutBrain;
  }

  void recordBirth(Luca cell)
  {
    if(cell == null || cell instanceof Predator)
    {
      return;
    }
    cohortFor(cell).births++;
  }

  void recordFood(Luca cell)
  {
    if(cell == null || cell instanceof Predator)
    {
      return;
    }
    cohortFor(cell).foodEvents++;
  }

  void recordDeath(Luca cell, String cause)
  {
    if(cell == null || cell instanceof Predator)
    {
      return;
    }

    NeuralCohortStats cohort = cohortFor(cell);
    cohort.deaths++;
    cohort.completedLifespanFrames += max(0, round(cell.lifespan - cell.life_remaining));

    if(cause.equals("starvation"))
    {
      cohort.starvationDeaths++;
    }
    else if(cause.equals("predation"))
    {
      cohort.predatorDeaths++;
    }
    else
    {
      cohort.lifespanDeaths++;
    }
  }

  int countActive(boolean neural)
  {
    int count = 0;
    for(Luca cell : all_prey)
    {
      if(belongsToNeuralCohort(cell) == neural)
      {
        count++;
      }
    }
    return count;
  }

  void update()
  {
    simulationFrames++;
    if(simulationFrames % sampleInterval == 0)
    {
      appendSample();
    }
  }

  void appendSample()
  {
    TableRow row = samples.addRow();
    row.setInt("simulation_frame", simulationFrames);
    writeCohort(row, "neural", withBrain, countActive(true));
    writeCohort(row, "non_neural", withoutBrain, countActive(false));
  }

  void writeCohort(TableRow row, String prefix, NeuralCohortStats cohort, int active)
  {
    row.setInt(prefix + "_active", active);
    row.setInt(prefix + "_births", cohort.births);
    row.setInt(prefix + "_deaths", cohort.deaths);
    row.setInt(prefix + "_starvation_deaths", cohort.starvationDeaths);
    row.setInt(prefix + "_predator_deaths", cohort.predatorDeaths);
    row.setInt(prefix + "_lifespan_deaths", cohort.lifespanDeaths);
    row.setLong(prefix + "_food_events", cohort.foodEvents);
    row.setFloat(prefix + "_mean_food_per_birth",
      cohort.births == 0 ? 0 : (float)cohort.foodEvents / cohort.births);
    row.setFloat(prefix + "_mean_completed_lifespan_frames",
      cohort.deaths == 0 ? 0 : (float)cohort.completedLifespanFrames / cohort.deaths);
  }

  void drawOverlay()
  {
    int neuralActive = countActive(true);
    int nonNeuralActive = countActive(false);
    pushStyle();
    noStroke();
    fill(0, 175);
    rect(12, height - 93, 310, 78, 8);
    fill(255);
    textSize(13);
    text("Neural cells: " + neuralActive + "   births/deaths: "
      + withBrain.births + "/" + withBrain.deaths, 23, height - 68);
    text("Other prey: " + nonNeuralActive + "   births/deaths: "
      + withoutBrain.births + "/" + withoutBrain.deaths, 23, height - 47);
    text("Press S to save neural_network_metrics CSV", 23, height - 26);
    popStyle();
  }

  void saveCsv()
  {
    appendSample();
    String filename = "neural_network_metrics_" + year()
      + nf(month(), 2) + nf(day(), 2) + "_"
      + nf(hour(), 2) + nf(minute(), 2) + nf(second(), 2) + ".csv";
    saveTable(samples, filename);
    println("Saved neural-network metrics: " + filename);
  }
}
