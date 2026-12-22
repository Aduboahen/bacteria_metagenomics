process AMRFINDERPLUS_MAGS {
    // detect antimicrobial resistance genes in MAGs with AMRFinderPlus
    tag "${bin_id}"
    label 'amrfinderplus'
    publishDir "${workflow.outputDir}/resistance/amrfinderplus", mode: 'copy', pattern: "*.tsv"

    input:
    tuple val(bin_id), path(genome)

    output:
    path "${bin_id}_amrfinderplus.tsv", emit: report

    script:
    """
    amrfinder \\
        --nucleotide "${genome}" \\
        --database "${params.amr_db}" \\
        --output "${bin_id}_amrfinderplus.tsv" \\
        --threads ${task.cpus}
    """
}

process AMRFINDERPLUS_CONTIGS {
    // detect antimicrobial resistance genes in Flye contigs with AMRFinderPlus
    tag "${sample_id}"
    label 'amrfinderplus'
    publishDir "${workflow.outputDir}/resistance/amrfinderplus", mode: 'copy', pattern: "*.tsv"

    input:
    tuple val(sample_id), path(contigs)

    output:
    path "${sample_id}_amrfinderplus_contigs.tsv", emit: report

    script:
    """
    amrfinder \\
        --nucleotide "${contigs}" \\
        --database "${params.amr_db}" \\
        --output "${sample_id}_amrfinderplus_contigs.tsv" \\
        --threads ${task.cpus}
    """
}
