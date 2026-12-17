params.CHECKMDB = "${params.dbdir}/CheckM2_database/uniref100.KO.1.dmnd"

process CHECKM2_BIN_QC {
    // run checkm2 on binned assemblies to
    // determine quality of bins present in metagenome
    label "checkm2"
    publishDir "${workflow.outputDir}/QC/", mode: 'copy'

    input:
    path bin_dir

    output:
    path "checkm"

    script:
    """
   		checkm2 predict --input ${bin_dir} --output-directory "checkm" \
   		--database_path ${params.CHECKMDB} \
   		--allmodels --threads ${task.cpus} --force

   		# dRep dereplicate ${workflow.outputDir}/drep -g ${bin_dir} -p ${task.cpus}
   		"""
}
