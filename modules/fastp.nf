process FASTPLONG_CLEAN_READS {
    tag "${sample_id}"
    publishDir "${workflow.outputDir}/QC/fastp", mode: 'copy', pattern: '*.{json,html}'
    publishDir "${workflow.outputDir}/fastq/fastp", mode: 'copy', pattern: '*.fastq.gz'

    input:
    tuple val(sample_id), path(read)
    val phred_qual
    val read_len

    output:
    tuple val(sample_id), path("${sample_id}_cleaned.fastq.gz"), emit: read
    path "${sample_id}_fastp.html"
    path "${sample_id}_fastp.json"

    script:
    """
   		fastplong -i ${read} -o ${sample_id}_cleaned.fastq.gz \
   			--qualified_quality_phred ${phred_qual} \
   			--length_required ${read_len} \
   			--html ${sample_id}_fastp.html \
   			--json ${sample_id}_fastp.json \
   			--thread ${task.cpus} > fastp_${sample_id}.log 2>fastp_${sample_id}.err
   		"""
}
