# Reconstrói o genoma consenso utilizando variantes do LoFreq e mascara regiões de baixa cobertura
rule bcftools_consensus:
    input:
        bed=str(PATHS['bedtools_consensus_mask_results']/"{sample}"/"{sample}.low_depth.bed"),
        vcf=str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.vcf.gz"),
        reference=str(PATHS['viral_reference_fasta']),
        fai=str(PATHS['viral_reference_fai']),
    output:
        consensus=str(PATHS['bcftools_consensus_results']/"{sample}"/"{sample}.bcftools.consensus.fasta"),
    params:
        ""
    threads:
        config['bcftools']['consensus']['threads'],
    resources:
        mem_mb=config['bcftools']['consensus']['mem_mb'],
    message:
        "Gerando genoma consenso da amostra {wildcards.sample} com BCFtools"
    log:
        stdout=str(PATHS['bcftools_consensus_logs']/"{sample}"/"{sample}_bcftools_consensus.stdout.log"),
        stderr=str(PATHS['bcftools_consensus_logs']/"{sample}"/"{sample}_bcftools_consensus.stderr.log"),
    benchmark:
        str(PATHS['bcftools_consensus_benchmarks']/"{sample}"/"{sample}_bcftools_consensus.tsv"),
    conda:
        "../envs/bcftools.yaml"
    shell:
        # Aplica as variantes e mascara as regiões de baixa cobertura com N
        "bcftools consensus "
            "-f {input.reference:q} "
            "-m {input.bed:q} "
            "{input.vcf:q} "
            "> {output.consensus:q} "
            "2> {log.stderr:q} "
