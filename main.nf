#!/usr/bin/env nextflow

nextflow.enable.dsl = 2

include { taxa_assign_assembly } from './sub_workflows/assembly_abundance'
include { create_contigs_catalogue } from './sub_workflows/contigs_catalogue'
include { bin_classify } from './sub_workflows/bin_classify_amr'

workflow {
	log.info(
		"""
			Bacterial metagenome analysis pipeline for assembly,
			taxonomic classification of MAGs, and AMR gene detection.

			=======Author=======
			James Osei-Mensa
			oseimensa@kccr.de
		"""
	)

	if (!(params.amr_tool in ['abricate', 'amrfinderplus', 'both'])) {
		error("Invalid params.amr_tool '${params.amr_tool}'. Use 'abricate', 'amrfinderplus', or 'both'.")
	}

	def fastq_ch = channel.fromPath("${params.inputdir}/*", type: 'dir', checkIfExists: true)
		.map { folder -> tuple(folder.name, folder) }
		.ifEmpty {
			error("No sample directories found in input directory: ${params.inputdir}")
		}

	taxa_assign_assembly(
		fastq_ch,
		params.base_quality,
		params.read_length,
		params.hosts,
	)

	create_contigs_catalogue(
		taxa_assign_assembly.out.contigs_file.collect(),
		taxa_assign_assembly.out.host_dep_reads,
	)

	all_bracken = taxa_assign_assembly.out.bracken_file.collect { bracken -> bracken[1] }

	bin_classify(
		all_bracken,
		create_contigs_catalogue.out.contigs_catalogue,
		create_contigs_catalogue.out.bam.collect(),
		params.bin_size,
	)
}
