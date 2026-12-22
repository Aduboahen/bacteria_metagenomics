process VAMB_BINNING {
    label "vamb"
    publishDir "${workflow.outputDir}", mode: 'copy'

    input:
    path contigs_catalogue
    // 'Input contigs catalogue (fasta)'
    path "bams/*"
    // sorted bam file mapped to contigs catalogue
    val bin_size

    output:
    path "vamb/bins", emit: 'bins' // directory containing vamb bins
    path "vamb/bins/*.fna", emit: 'fasta' // vamb generated fasta files for each bin
    path "vamb"

    script:
    """
   			vamb bin default --fasta ${contigs_catalogue} --outdir "vamb" --bamdir bams --minfasta ${bin_size} -p ${task.cpus} --seed 373
   		"""
}

process VAMB_CONCAT {
    label "vamb"
    publishDir "${workflow.outputDir}/contigs", mode: 'copy', pattern: "*"

    input:
    path contigs_files // 'Path to saamebled contigs files for all samples'

    output:
    path "contigs_catalogue.fna.gz", emit: contigs_catalogue // 'Concatenated contigs in FASTA format'
    path "contigs_catalogue.mmi" // contigs catalogue index file

    script:
    """
 			python ${params.vamb_concat} contigs_catalogue.fna.gz ${contigs_files}

  			minimap2 -d contigs_catalogue.mmi contigs_catalogue.fna
  		"""
}
