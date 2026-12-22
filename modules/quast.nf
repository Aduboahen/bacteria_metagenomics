process QUAST_EVALUATE {
    // evaluate the quality of VAMB-generated MAGs with QUAST
    tag "${bin_id}"
    label 'quast'
    publishDir "${workflow.outputDir}/QC/quast", mode: 'copy', pattern: "*"

    input:
    tuple val(bin_id), path(mag)

    output:
    path "${bin_id}", emit: report

    script:
    """
    quast.py \\
        --output-dir "${bin_id}" \\
        --threads ${task.cpus} \\
        --min-contig 0 \\
        "${mag}"
    """
}

process METAQUAST_EVALUATE {
    // compare the Flye assemblies from all samples with MetaQUAST
    tag "flye_assemblies"
    label 'quast'
    publishDir "${workflow.outputDir}/QC/metaquast", mode: 'copy', pattern: "*"

    input:
    path assemblies

    output:
    path "metaquast", emit: report

    script:
    """
    metaquast.py \\
        --output-dir metaquast \\
        --threads ${task.cpus} \\
        --min-contig 0 \\
        ${assemblies.join(' ')}
    """
}
