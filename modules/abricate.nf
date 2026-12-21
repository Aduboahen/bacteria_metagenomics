process ABRICATE_RAW_READS {
    // run abricate on raw reads to
    // determine resistance genes present in metagenome
    label 'abricate'
    publishDir "${workflow.outputDir}/resistance", mode: 'copy', pattern: '*.csv'

    input:
    path(raw_fastq)

    output:
    path "raw_reads_resistance_genes.csv"

    script:
    """
        abricate --threads ${task.cpus} --csv --quiet ${raw_fastq} > raw_reads_resistance_genes.csv
        ${params.format_abricate} --abricate raw_reads_resistance_genes.csv
        """
}

process ABRICATE_MAGS {
    // run abricate on binned assemblies to
    // determine resistance genes present in metagenome
    label 'abricate'
    publishDir "${workflow.outputDir}/resistance", mode: 'copy', pattern: '*.csv'

    input:
    path mag_bins

    output:
    path "mags_resistance_genes.csv"

    script:
    """
        abricate --threads ${task.cpus} --csv --quiet  ${mag_bins} > mags_resistance_genes.csv
        ${params.format_abricate} --abricate mags_resistance_genes.csv
        """
}
