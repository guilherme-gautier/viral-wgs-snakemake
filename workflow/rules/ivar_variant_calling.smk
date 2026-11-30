# Executa a chamada de variantes com iVar sobre os alinhamentos produzidos pelo Bowtie2
rule ivar_variant_calling:
    input:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
        reference=str(PATHS['viral_reference_fasta']),
    output:
        variants=str(PATHS['ivar_variant_calling_results']/"{sample}"/"{sample}.ivar.tsv"),
    params:
        prefix=str(PATHS['ivar_variant_calling_results']/"{sample}"/"{sample}.ivar"),
        max_depth=config['ivar']['variant_calling']['max_depth'],
        samtools_min_mapq=config['ivar']['variant_calling']['samtools_min_mapq'],
        samtools_min_baseq=config['ivar']['variant_calling']['samtools_min_baseq'],
        ivar_baseq=config['ivar']['variant_calling']['ivar_baseq'],
        allele_freq=config['ivar']['variant_calling']['allele_freq'],
        min_depth=config['ivar']['variant_calling']['min_depth'],
    threads:
        config['ivar']['variant_calling']['threads'],
    resources:
        mem_mb=config['ivar']['variant_calling']['mem_mb'],
    message:
        "Chamada de variantes da amostra {wildcards.sample} com iVar"
    log:
        stdout=str(PATHS['ivar_variant_calling_logs']/"{sample}"/"{sample}_ivar_variant_calling.stdout.log"),
        stderr=str(PATHS['ivar_variant_calling_logs']/"{sample}"/"{sample}_ivar_variant_calling.stderr.log"),
    benchmark:
        str(PATHS['ivar_variant_calling_benchmarks']/"{sample}"/"{sample}_ivar_variant_calling.tsv"),
    conda:
        "../envs/ivar.yaml"
    shell:
        # Gera o pileup a partir do BAM e envia sua saída diretamente ao iVar
        "samtools mpileup "
            "-d {params.max_depth} "
            "-q {params.samtools_min_mapq} "
            "-Q {params.samtools_min_baseq} "
            "-f {input.reference:q} "
            "{input.bam:q} "
            "2> {log.stderr:q} | "
        
        # Realiza a chamada de variantes a partir do pileup
        "ivar variants "
            "-p {params.prefix:q} "
            "-q {params.ivar_baseq} "
            "-t {params.allele_freq} "
            "-m {params.min_depth} "
            "-r {input.reference:q} "
            "> {log.stdout:q} "
            "2>> {log.stderr:q} "
