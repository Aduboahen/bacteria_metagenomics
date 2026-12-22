process AGB_VISUALISE {
    // visualise the Flye assembly graph with Assembly Graph Browser
    tag "${sample_id}"
    label 'agb'
    publishDir "${workflow.outputDir}/assembly/agb", mode: 'copy', pattern: "*"

    input:
    tuple val(sample_id), path(flye_dir)

    output:
    path "${sample_id}_agb", emit: viewer

    script:
    """
    agb.py \\
        -i "${flye_dir}" \\
        -a flye \\
        -o "${sample_id}_agb" \\
        -t ${task.cpus} \\
        --meta
    """
}
