// Small heritable feed-forward controller used only by nucleated prey.
// It has no training framework or runtime dependency: natural selection acts
// on the weights as offspring inherit and mutate them.
class NeuralController
{
  static final int INPUT_COUNT = 9;
  static final int HIDDEN_COUNT = 6;
  static final int OUTPUT_COUNT = 2;
  static final float WEIGHT_LIMIT = 1.5f;
  static final float INITIAL_WEIGHT_RANGE = 0.20f;
  static final float MUTATION_STEP = 0.12f;

  float[][] inputWeights;
  float[] hiddenBiases;
  float[][] outputWeights;
  float[] outputBiases;

  NeuralController()
  {
    inputWeights = new float[HIDDEN_COUNT][INPUT_COUNT];
    hiddenBiases = new float[HIDDEN_COUNT];
    outputWeights = new float[OUTPUT_COUNT][HIDDEN_COUNT];
    outputBiases = new float[OUTPUT_COUNT];

    for(int h = 0; h < HIDDEN_COUNT; h++)
    {
      hiddenBiases[h] = random(-INITIAL_WEIGHT_RANGE, INITIAL_WEIGHT_RANGE);
      for(int i = 0; i < INPUT_COUNT; i++)
      {
        inputWeights[h][i] = random(-INITIAL_WEIGHT_RANGE, INITIAL_WEIGHT_RANGE);
      }
    }
    for(int o = 0; o < OUTPUT_COUNT; o++)
    {
      outputBiases[o] = random(-INITIAL_WEIGHT_RANGE, INITIAL_WEIGHT_RANGE);
      for(int h = 0; h < HIDDEN_COUNT; h++)
      {
        outputWeights[o][h] = random(-INITIAL_WEIGHT_RANGE, INITIAL_WEIGHT_RANGE);
      }
    }
  }

  NeuralController(NeuralController parent, float mutationRate)
  {
    this.inputWeights = new float[HIDDEN_COUNT][INPUT_COUNT];
    this.hiddenBiases = new float[HIDDEN_COUNT];
    this.outputWeights = new float[OUTPUT_COUNT][HIDDEN_COUNT];
    this.outputBiases = new float[OUTPUT_COUNT];

    for(int h = 0; h < HIDDEN_COUNT; h++)
    {
      this.hiddenBiases[h] = mutateWeight(parent.hiddenBiases[h], mutationRate);
      for(int i = 0; i < INPUT_COUNT; i++)
      {
        this.inputWeights[h][i] = mutateWeight(parent.inputWeights[h][i], mutationRate);
      }
    }
    for(int o = 0; o < OUTPUT_COUNT; o++)
    {
      this.outputBiases[o] = mutateWeight(parent.outputBiases[o], mutationRate);
      for(int h = 0; h < HIDDEN_COUNT; h++)
      {
        this.outputWeights[o][h] = mutateWeight(parent.outputWeights[o][h], mutationRate);
      }
    }
  }

  NeuralController copyAndMutate(float mutationRate)
  {
    return new NeuralController(this, mutationRate);
  }

  float mutateWeight(float value, float mutationRate)
  {
    if(random(1) < mutationRate)
    {
      value += random(-MUTATION_STEP, MUTATION_STEP);
    }
    return constrain(value, -WEIGHT_LIMIT, WEIGHT_LIMIT);
  }

  float[] evaluate(float[] inputs)
  {
    float[] hidden = new float[HIDDEN_COUNT];
    for(int h = 0; h < HIDDEN_COUNT; h++)
    {
      float sum = hiddenBiases[h];
      for(int i = 0; i < INPUT_COUNT; i++)
      {
        sum += inputWeights[h][i] * inputs[i];
      }
      hidden[h] = (float)Math.tanh(sum);
    }

    float[] outputs = new float[OUTPUT_COUNT];
    for(int o = 0; o < OUTPUT_COUNT; o++)
    {
      float sum = outputBiases[o];
      for(int h = 0; h < HIDDEN_COUNT; h++)
      {
        sum += outputWeights[o][h] * hidden[h];
      }
      outputs[o] = (float)Math.tanh(sum);
    }
    return outputs;
  }
}
