class Biome
{
    ArrayList<Species> b;
    Species new_spec = null;
    int globalSpeciationCooldown = 0;
    
    Biome()
    {
        b = new ArrayList<Species>();
    }

    void run()
    {
        if(globalSpeciationCooldown > 0)
        {
            globalSpeciationCooldown--;
        }

        Iterator<Species> it = b.iterator();
        while(it.hasNext())
        {
            Species s = it.next();
            s.run();
            // Allow both prey and predators to branch, but not every frame:
            // the population and per-lineage cooldown keep species growth steady.
            if(globalSpeciationCooldown == 0
                && s.all_in_species.size() >= 2 && s.speciationCooldown == 0
                && random(1) < 0.0015)
            {
                new_spec = s.speciate(s.all_in_species.get(0));
                s.speciationCooldown = Species.SPECIATION_COOLDOWN_FRAMES;
                globalSpeciationCooldown = 600;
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
            Species replacementPredator = new Species(1);
            b.add(replacementPredator);
            // The regular species loop has already finished. Run the new
            // lineage now so a zero-population frame is not shown before it
            // appears on the next update.
            replacementPredator.run();
        }
    }
}
