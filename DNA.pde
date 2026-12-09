class DNA
{
    float[] genes;
    DNA()
    {
        this.genes = new float[10];
        for(int i = 0; i < this.genes.length; i++)
        {
            // Start in a moderate range so founder traits vary without
            // clustering at the extremes of each gene's range.
            this.genes[i] = random(0.35f, 0.65f);
        }
    }

    DNA(float[] newgenes)
    {
        this.genes = new float[newgenes.length];
        for(int i = 0; i < newgenes.length; i++)
        {
            this.genes[i] = newgenes[i];
        }
    }
    
    DNA copy()
    {
        float[] newgenes = new float[this.genes.length];
        for(int i = 0; i < this.genes.length; i++)
        {
            newgenes[i] = this.genes[i];
        }
        return new DNA(newgenes);
    }
}
