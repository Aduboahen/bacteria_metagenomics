params.skani_db = "${params.dbdir}/skani_db"
process GTDB_CLASSIFY {
    // classify assembled genomes

    publishDir "${workflow.outputDir}/classification", mode: 'copy'

    input:
    path bins // MAG bins from vamb

    output:
    path "gtdb"

    script:
    """
  		gtdbtk classify_wf --genome_dir ${bins} --out_dir gtdb --cpus ${task.cpus} --pplacer_cpus 1 --tmpdir ${task.workDir} --skani_sketch_dir ${params.skani_db}
  		"""
}
