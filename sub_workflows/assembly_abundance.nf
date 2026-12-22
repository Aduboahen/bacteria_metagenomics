#!/usr/bin/env nextflow

nextflow.enable.dsl = 2

// module
include { FASTCAT } from '../modules/fastcat'
include { FASTPLONG_CLEAN_READS } from '../modules/fastp'
include { KRAKEN2_ASSIGN_TAXA } from '../modules/kraken'
include { MINIMAP2_REMOVE_HOST_READS } from '../modules/minimap2'
include { FLYE_ASSEMBLE } from '../modules/flye'
include { BRACKEN_ABUNDANCE } from '../modules/bracken'
include { KRONA_VISUALISE } from '../modules/krona'
include { ALPHA_DIVERSITY } from '../modules/diversity'
include { METAQUAST_EVALUATE } from '../modules/quast'
include { AGB_VISUALISE } from '../modules/agb'
include { AMRFINDERPLUS_CONTIGS } from '../modules/amrfinderplus'
include { ABRICATE_CONTIGS } from '../modules/abricate'


workflow taxa_assign_assembly {
	take:
	fastq_ch
	base_quality
	read_length
	hosts

	main:
	FASTCAT(fastq_ch)
	FASTPLONG_CLEAN_READS(FASTCAT	.out, base_quality, read_length)
	MINIMAP2_REMOVE_HOST_READS(FASTPLONG_CLEAN_READS.out.read, hosts)
	KRAKEN2_ASSIGN_TAXA(MINIMAP2_REMOVE_HOST_READS.out)
	BRACKEN_ABUNDANCE(KRAKEN2_ASSIGN_TAXA.out.kraken_report)
	KRONA_VISUALISE(BRACKEN_ABUNDANCE.out.bracken_report)
	ALPHA_DIVERSITY(BRACKEN_ABUNDANCE.out.bracken_file)
	FLYE_ASSEMBLE(MINIMAP2_REMOVE_HOST_READS.out)
	AGB_VISUALISE(
		FLYE_ASSEMBLE.out.output_dir.map { assembly_dir ->
			tuple(assembly_dir.baseName, assembly_dir)
		}
	)
	METAQUAST_EVALUATE(FLYE_ASSEMBLE.out.contigs_file.collect())
	if (params.amr_tool in ['amrfinderplus', 'both']) {
		AMRFINDERPLUS_CONTIGS(
			FLYE_ASSEMBLE.out.contigs_file.map { assembly ->
				tuple(assembly.baseName.replace('.assembly', ''), assembly)
			}
		)
	}
	if (params.amr_tool in ['abricate', 'both']) {
		ABRICATE_CONTIGS(FLYE_ASSEMBLE.out.contigs_file.collect())
	}


	emit:
	contigs_file = FLYE_ASSEMBLE.out.contigs_file
	host_dep_reads = MINIMAP2_REMOVE_HOST_READS.out
	bracken_file = BRACKEN_ABUNDANCE.out.bracken_file
}
