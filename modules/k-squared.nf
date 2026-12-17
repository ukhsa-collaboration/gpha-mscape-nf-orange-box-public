#!/usr/bin/env nextflow

process KRAKEN {
    /*
        This process takes a sample fastq(s) and runs kraken against the
        reads using the specified reference database.

        Inputs:
            - meta: Sample metadata - climb id
            - single_end: Boolean that is true if reads are single end, false
              if they are paired end
            - reads: Path to read(s) - one path if single end, two paths
              if paired end
            - scan_name: Taxonomic group of interest
            - kraken_db: Path to kraken_db
        Outputs:
            - meta: Sample metadata
            - kraken_out: Kraken outfile
            - kraken_report: Kraken report file
            - kraken_version: File containing kraken version information
    */
    container 'quay.io/biocontainers/kraken2:2.17.2--pl5321h3be2455_0'
    label 'process_high'
    label 'process_high_memory'
    tag "${meta.climb_id}"
    publishDir "${params.outdir}/ksquared_${scan_name}/", mode: 'copy'

    input:
        tuple val(meta), val(single_end), path(reads)
        val scan_name
        path kraken_db

    output:
       tuple val(meta), path("${meta.climb_id}_${scan_name}_kraken_out.txt"), path("${meta.climb_id}_${scan_name}_kraken_report.txt"), path("${meta.climb_id}_${scan_name}_kraken_version.txt"), emit: kraken_files

    script:
    def input_cmd = single_end ? "${reads}" : "--paired ${reads[0]} ${reads[1]}"
    """
    kraken2 --version | head -1 > ${meta.climb_id}_${scan_name}_kraken_version.txt
    kraken2 \\
    --db ${kraken_db} \\
    --confidence ${params.kraken_confidence} \\
    --output ${meta.climb_id}_${scan_name}_kraken_out.txt \\
    --report ${meta.climb_id}_${scan_name}_kraken_report.txt \\
    --threads ${task.cpus} \\
    --memory-mapping \\
    ${input_cmd}
    """

    stub:
    def input_cmd = single_end ? "${reads}" : "--paired ${reads[0]} ${reads[1]}"
    """
    echo ${input_cmd}
    touch ${meta.climb_id}_${scan_name}_kraken_out.txt
    touch ${meta.climb_id}_${scan_name}_kraken_report.txt
    touch ${meta.climb_id}_${scan_name}_kraken_version.txt
    """
}


process SUMMARISE_KRAKEN {
    /*
        This process takes the results of a kraken run and extracts the
        results for the taxa of interest and reformats them.

        Inputs:
            - meta: Sample metadata - climb id
            - kraken_out: Kraken outfile
            - kraken_report: Kraken report file
            - kraken_version: String containing kraken version
            - scan_name: Taxonomic group of interest
        Outputs:
            - meta: Sample metadata
            - *_taxa.txt: List of taxids in sample
            - *_taxacounts.txt: List of taxids and counts in sample
            - *_lineages.txt: Lineages for taxids in sample
            - *_reclassification.analysis_fields.json: Onyx analysis json
    */
    container 'ghcr.io/ukhsa-collaboration/gpha-mscape-kraken-rank-reclassification:1.0.10'
    label 'process_low'
    tag "${meta.climb_id}"
    publishDir "${params.outdir}/ksquared_${scan_name}/", mode: 'copy'

    input:
        tuple val(meta), path(kraken_out), path(kraken_report), val(kraken_version)
        val scan_name
        path kraken_db

    output:
        tuple val(meta), path("${meta.climb_id}_taxacounts.txt"), path("${meta.climb_id}_taxa.txt"), path("${meta.climb_id}_lineages.txt"), path("${meta.climb_id}.${scan_name}_reclassification.analysis_fields.json"), emit: results

    script:
    """
    classify run-reclassification \\
    --sample-id ${meta.climb_id} \\
    --report ${kraken_report} \\
    --microbe ${scan_name} \\
    --tp-database ${params.taxaplease_db} \\
    --ncbi-database ${kraken_db}/taxonomy/ \\
    --out-dir . \\
    --server ${params.server} \\
    --methods-info "${kraken_version.text},${params.kraken_confidence},${kraken_db.baseName},${kraken_db}/taxonomy/,${file(params.taxaplease_db).baseName}"
    """

    stub:
    """
    touch ${meta.climb_id}_taxacounts.txt
    touch ${meta.climb_id}_taxa.txt
    touch ${meta.climb_id}_lineages.txt
    echo '{}' > ${meta.climb_id}.${scan_name}_reclassification.analysis_fields.json
    """

}
