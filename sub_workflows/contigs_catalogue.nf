#!/usr/bin/env nextflow

nextflow.enable.dsl = 2

// module
include { VAMB_CONCAT } from '../modules/vamb'
include { MINIMAP2_MAP_CATALOGUE } from '../modules/minimap2'

workflow create_contigs_catalogue {
	take:
	contigs_files
	host_dep_reads

	main:
	VAMB_CONCAT(contigs_files)
	MINIMAP2_MAP_CATALOGUE(VAMB_CONCAT(contigs_files).out.contigs_catalogue, host_dep_reads)

	emit:
	contigs_catalogue = VAMB_CONCAT.out.contigs_catalogue
	bam = MINIMAP2_MAP_CATALOGUE.out.bam
}
