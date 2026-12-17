params.reads_dir   = '/data/sequencer/run1/fastq_pass'   // where the sequencer writes reads
params.state_file  = "${projectDir}/state/processed_reads.txt"
outputDir      = "${projectDir}/results"
params.min_age_min = 5          // ignore files modified in the last N min (may still be written)
params.batch_id    = new Date().format('yyyyMMdd_HHmmss')

process FETCH_NEW_READS {
    cache false                 // must re-check the directory every run

    output:
    path 'new_reads.txt', emit: manifest

    script:
    """
    mkdir -p "\$(dirname ${params.state_file})"
    touch "${params.state_file}"

    find "${params.reads_dir}" -type f \\( -name '*.fastq' -o -name '*.fastq.gz' \\) \\
         -mmin +${params.min_age_min} | sort > all_reads.txt
    sort "${params.state_file}" > done_reads.txt

    # files present now but not yet processed
    comm -23 all_reads.txt done_reads.txt > new_reads.txt

    echo "New read files found: \$(wc -l < new_reads.txt)"
    """
}