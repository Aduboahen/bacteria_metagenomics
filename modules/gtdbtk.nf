process GTDB_CLASSIFY {
    // classify assembled genomes

    publishDir "${params.outdir}/${params.run_date}/classification", mode: 'copy'

    input:
    path bins // MAG bins from vamb

    output:
    path "gtdb"

    script:
    """
  		gtdbtk classify_wf --genome_dir ${bins} --out_dir gtdb --cpus ${task.cpus} --pplacer_cpus 1 --tmpdir ${task.workDir} --skani_sketch_dir ${params.skanidir}
  		"""
}
