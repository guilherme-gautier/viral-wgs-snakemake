# Avalia a cobertura horizontal (coverage) e vertical (depth) do alinhamento
rule samtools_coverage_depth:
    input:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
    output:
        coverage=str(PATHS['samtools_coverage_depth_results']/"{sample}"/"{sample}.coverage.tsv"),
        depth=str(PATHS['samtools_coverage_depth_results']/"{sample}"/"{sample}.depth.tsv"),
    params:
        min_mapq=config['samtools_coverage_depth']['min_mapq'],
        min_baseq=config['samtools_coverage_depth']['min_baseq'],
    threads:
        config['samtools_coverage_depth']['threads'],
    resources:
        mem_mb=config['samtools_coverage_depth']['mem_mb'],
    message:
        "Avaliando a cobertura horizontal e vertical da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['samtools_coverage_depth_logs']/"{sample}"/"{sample}_samtools_coverage_depth.stdout.log"),
        stderr=str(PATHS['samtools_coverage_depth_logs']/"{sample}"/"{sample}_samtools_coverage_depth.stderr.log"),
    benchmark:
        str(PATHS['samtools_coverage_depth_benchmarks']/"{sample}"/"{sample}_samtools_coverage_depth.tsv"),
    conda:
        "../envs/samtools.yaml"
    shell:
        # Identificação do cálculo de cobertura horizontal no arquivo de log
        "printf '\\n[ samtools coverage | MAPQ {params.min_mapq} | BaseQ {params.min_baseq} ]\\n' >> {log.stderr:q} && "

        # Calcula a cobertura horizontal
        "samtools coverage "
            "-q {params.min_mapq} "
            "-Q {params.min_baseq} "
            "{input.bam:q} "
            "-o {output.coverage:q} "
            ">> {log.stdout:q} "
            "2>> {log.stderr:q} && "
        
        # Identificação do cálculo de cobertura vertical no arquivo de log
        "printf '\\n [ samtools depth | MAPQ {params.min_mapq} | BaseQ {params.min_baseq} ]\\n' >> {log.stderr:q} && "

        # Calcula a cobertura vertical, incluindo posições sem cobertura
        "samtools depth "
            "-a "
            "-q {params.min_baseq} "
            "-Q {params.min_mapq} "
            "{input.bam:q} "
            "-o {output.depth:q} "
            ">> {log.stdout:q} "
            "2>> {log.stderr:q} "
