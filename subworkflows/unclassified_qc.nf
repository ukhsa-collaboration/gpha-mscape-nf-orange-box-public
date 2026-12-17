#!/usr/bin/env nextflow
include { FASTQ_READ_STATS        } from "../modules/unclassified_qc.nf"
include { CREATE_READQC_ONYX_JSON } from "../modules/unclassified_qc.nf"

workflow UNCLASSIFIED_QC_ANALYSIS {

    take:
    sample_ch // one samplesheet row per item, used as the meta map

    main:

    ch_reads_unclass = sample_ch
    .map { meta ->
        def reads = meta
            .findAll { key, value ->
                key.toString().contains('unclassified_reads') && value
            }
            .values()
            .collect { value -> file(value) }

        tuple(meta, reads)
    }
    .filter { meta, reads -> !reads.isEmpty() }
    //ch_reads_unclass.view { it -> "input_data: ${it}" }
    FASTQ_READ_STATS(ch_reads_unclass)

    ch_readqc = FASTQ_READ_STATS.out.readQC
        .map { meta, readQC_file, stats_files ->
            def stats_list = (stats_files instanceof List) ? stats_files : [stats_files]
            tuple(meta, readQC_file.text.trim(), stats_list)
        }

    CREATE_READQC_ONYX_JSON(ch_readqc)

    emit:
    // tuple(meta, analysis_json, [log, stats...])
    results = CREATE_READQC_ONYX_JSON.out.results
        .map { meta, json, log, stats -> tuple(meta, json, [log] + [stats].flatten()) }
}
