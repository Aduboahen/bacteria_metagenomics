process QUAST_EVALUATE {
    // evaluate the quality of the Flye assembly with QUAST
    tag "${sample_id}"
    label 'quast'
    publishDir "${workflow.outputDir}/QC/quast", mode: 'copy', pattern: "*"

    input:
    tuple val(sample_id), path(assembly)

    output:
    path "${sample_id}_quast", emit: report

    script:
    """
    quast.py \\
        --output-dir "${sample_id}_quast" \\
        --threads ${task.cpus} \\
        --min-contig 0 \\
        "${assembly}"
    """
}
