process BRACKEN_ABUNDANCE {
    tag "${sample_id}"
    // run bracken on kraken2 report to determine abundance of taxa in metagenome
    publishDir "${workflow.outputDir}/bracken/abundance", mode: 'copy', pattern: "*.bracken"
    publishDir "${workflow.outputDir}/bracken/report", mode: 'copy', pattern: "*.breport"

    input:
    tuple val(sample_id), path(kraken_report)

    output:
    tuple val(sample_id), path("${sample_id}.breport"), emit: bracken_report
    // 'Bracken report file'
    tuple val(sample_id), path("${sample_id}.bracken"), emit: bracken_file

    script:
    """
   		bracken -d ${params.KRAKEN2DB} -i ${kraken_report} -o ${sample_id}.bracken -w ${sample_id}.breport -r 100 -l S -t ${task.cpus}
   		"""
}
