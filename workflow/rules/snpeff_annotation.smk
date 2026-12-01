# Anota as variantes genômicas identificadas pelo LoFreq utilizando o banco personalizado do SnpEff
rule snpeff_annotation:
    input:
        vcf=str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.vcf.gz"),
        config_file=str(PATHS['snpeff_custom_database']/"snpEff.config"),
        database=str(PATHS['snpeff_custom_database']/config['snpeff']['genome_id']/"snpEffectPredictor.bin"),
    output:
        vcf=str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.vcf"),
        html=str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.html"),
        csv=str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.csv"),
        genes_txt=str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.genes.txt"),
    params:
        genome_id=config['snpeff']['genome_id'],
        no_intergenic=("-no-intergenic" if config['snpeff']['no_intergenic'] else ""),
    threads:
        config['snpeff']['threads'],
    resources:
        mem_mb=config['snpeff']['mem_mb'],
    message:
        "Anotando variantes da amostra {wildcards.sample} com o SnpEff",
    log:
        stdout=str(PATHS['snpeff_annotation_logs']/"{sample}"/"{sample}_snpeff_annotation.stdout.log"),
        stderr=str(PATHS['snpeff_annotation_logs']/"{sample}"/"{sample}_snpeff_annotation.stderr.log"),
    benchmark:
        str(PATHS['snpeff_annotation_benchmarks']/"{sample}"/"{sample}_snpeff_annotation.tsv"),
    conda:
        "../envs/snpeff.yaml"
    shell:
        "snpEff ann "
            "-c {input.config_file:q} "
            "-nodownload "
            "-hgvs "
            "-sequenceOntology "
            "{params.no_intergenic} "
            "-stats {output.html:q} "
            "-csvStats {output.csv:q} "
            "{params.genome_id:q} "
            "{input.vcf:q} "
            "> {output.vcf:q} "
            "2> {log.stderr:q} "
