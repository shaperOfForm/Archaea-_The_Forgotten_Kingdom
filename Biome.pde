class Biome
{
    // Predators are kept in the biome too, but do not count toward this cap.
    static final int MAX_PREY_SPECIES = 3;

    ArrayList<Species> b;
    Species new_spec = null;
    
    Biome()
    {
        b = new ArrayList<Species>();
    }

    void run()
    {
        int preySpeciesCount = 0;
        for(Species species : b)
        {
            if(species != null && species.all_in_species.size() > 0
                && !(species.all_in_species.get(0) instanceof Predator))
            {
                preySpeciesCount++;
            }
        }

        Iterator<Species> it = b.iterator();
        while(it.hasNext())
        {
            Species s = it.next();
            s.run();
            if(s.all_in_species.size() > 0 && !(s.all_in_species.get(0) instanceof Predator))
            {
                if(preySpeciesCount < MAX_PREY_SPECIES)
                {
                    // The new species starts with an offspring of a Luca from
                    // this species. Keep the parent in its existing species.
                    new_spec = s.speciate(s.all_in_species.get(0));
                    break;
                }
            }
        }
        // Second loop: Check if any Luca instances should be removed
        Iterator<Species> it2 = b.iterator();
        while(it2.hasNext())
        {
            Species s = it2.next();
            if(s.all_in_species.size() == 0)
            {
                it2.remove();
                s = null;
            }
        }

        if(new_spec != null)
        {
            //new_species.all_in_species.addAll(new_lucas);
            b.add(new_spec);
            //new_species = null;
            new_spec.run();
        }
        //e.biome.b.run();
        new_spec = null;

        boolean spawn_pred = true;
        for(Species s: b)
        {
            if(s != null && s.all_in_species.size() != 0 && s.all_in_species.get(0) instanceof Predator)
            {
                spawn_pred = false;
            }
        }
        if(spawn_pred)
        {
            b.add(new Species(1));
        }
    }
}
