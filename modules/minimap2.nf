process MINIMAP2_REMOVE_HOST_READS {
    // remove host reads
    tag "${sample_id}"
    label "mapping"
    publishDir "${workflow.outputDir}/fastq/host_depleted", mode: 'copy', pattern: "*.fastq.gz"

    input:
    tuple val(sample_id), path(read)
    // 'Input read file (fastq)'
    path hosts

    output:
    tuple val(sample_id), path("${sample_id}_host_depleted.fastq.gz")

    script:
    """
   			minimap2 -ax map-ont -t ${task.cpus} ${hosts} ${read} | \
   			samtools sort | \
   			samtools view -f 4 | \
   			samtools fastq - > ${sample_id}_host_depleted.fastq

   			gzip ${sample_id}_host_depleted.fastq
   		"""
}


process MINIMAP2_MAP_CATALOGUE {
    // map host depleted reads to mag catalogue
    tag "${sample_id}"
    label "mapping"
    publishDir "${workflow.outputDir}/bams", mode: 'copy', pattern: "*.bam"
    publishDir "${workflow.outputDir}/bams", mode: 'copy', pattern: "*.stats"
    publishDir "${workflow.outputDir}/bams", mode: 'copy', pattern: "*.idxstats"
    publishDir "${workflow.outputDir}/bams", mode: 'copy', pattern: "*.bai"

    input:
    path contigs_catalogue
    tuple val(sample_id), path(read)

    output:
    path ("${sample_id}.bam"), emit: bam
    path "${sample_id}.bam.stats"
    path "${sample_id}.bam.idxstats"
    path ("${sample_id}.bam.bai"), emit: bai

    script:
    """
   		minimap2 -ax map-ont -t ${task.cpus} ${contigs_catalogue} ${read} | samtools sort - | samtools view -F 3844 -b -o ${sample_id}.bam -@ ${task.cpus}

   		samtools index ${sample_id}.bam > ${sample_id}.bam.bai

   		samtools idxstats ${sample_id}.bam > ${sample_id}.bam.idxstats

   		samtools stats ${sample_id}.bam > ${sample_id}.bam.stats
   		"""
}
