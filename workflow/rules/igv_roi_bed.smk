# Converte regiões específicas do GFF3 para BED
rule igv_roi_bed:
    input:
        gff3=str(PATHS['viral_reference_gff3']),
    output:
        bed=str(PATHS['igv_roi_bed_results']/config['igv_roi_bed']['filename']),
    params:
        feature=config['igv_roi_bed']['feature'],
    threads:
        config['igv_roi_bed']['threads'],
    resources:
        mem_mb=config['igv_roi_bed']['mem_mb'],
    message:
        "Gerando arquivo BED para visualização no IGV"
    log:
        stdout=str(PATHS['igv_roi_bed_logs']/"igv_roi_bed.stdout.log"),
        stderr=str(PATHS['igv_roi_bed_logs']/"igv_roi_bed.stderr.log"),
    benchmark:
        str(PATHS['igv_roi_bed_benchmarks']/"igv_roi_bed.tsv"),
    conda:
        "../envs/bedops.yaml"
    shell:
        "(gff2bed < {input.gff3:q} | "

        "awk "
            "-F '\\t' "
            "-v feature={params.feature:q} "
            "'BEGIN {{ OFS = \"\\t\" }} "
            "$8 == feature {{ print $1, $2, $3, $10 }}') "

        "> {output.bed:q} "
        "2> {log.stderr:q} "
