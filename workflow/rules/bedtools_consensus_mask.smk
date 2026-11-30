# Identifica regiões de baixa cobertura para mascaramento do genoma consenso
rule bedtools_consensus_mask:
    input:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
    output:
        bed=str(PATHS['bedtools_consensus_mask_results']/"{sample}"/"{sample}.low_depth.bed"),
    params:
        min_depth=config['bedtools']['consensus_mask']['min_depth'],
    threads:
        config['bedtools']['consensus_mask']['threads'],
    resources:
        mem_mb=config['bedtools']['consensus_mask']['mem_mb'],
    message:
        "Identificando regiões para mascaramento do consenso da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['bedtools_consensus_mask_logs']/"{sample}"/"{sample}_bedtools_consensus_mask.stdout.log"),
        stderr=str(PATHS['bedtools_consensus_mask_logs']/"{sample}"/"{sample}_bedtools_consensus_mask.stderr.log"),
    benchmark:
        str(PATHS['bedtools_consensus_mask_benchmarks']/"{sample}"/"{sample}_bedtools_consensus_mask.tsv"),
    conda:
        "../envs/bedtools.yaml"
    shell:
        # Calcula a cobertura em formato BEDGraph, incluindo regiões sem cobertura
        "bedtools genomecov "
            "-ibam {input.bam:q} "
            "-bga "
            "2> {log.stderr:q} | "
        
        # Seleciona intervalos com cobertura inferior ao limite estabelecido
        "awk -v min_depth={params.min_depth} '$4 < min_depth' "
            "> {output.bed:q} "
            "2>> {log.stderr:q} "
