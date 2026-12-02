# Remove variantes para facilitar a inspeção
rule snpsift_filter:
    input:
        vcf=str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.vcf"),
    output:
        filtered_vcf=str(PATHS['snpsift_filter_results']/"{sample}"/"{sample}.snpeff.filtered.vcf"),
    params:
        expression=config['snpsift']['expression'],
    threads:
        config['snpsift']['mem_mb'],
    message:
        "Filtrando variantes: {wildcards.sample}"
    log:
        stdout=str(PATHS['snpsift_filter_logs']/"{sample}"/"{sample}_snpsift_filter.stdout.log"),
        stderr=str(PATHS['snpsift_filter_logs']/"{sample}"/"{sample}_snpsift_filter.stderr.log"),
    benchmark:
        str(PATHS['snpsift_filter_benchmarks']/"{sample}"/"{sample}_snpsift_filter.tsv"),
    conda:
        "../envs/snpsift.yaml"
    shell:
        "SnpSift filter "
            "{params.expression:q} "
            "{input.vcf:q} "
            "> {output.filtered_vcf:q} "
            "2> {log.stderr:q} "
