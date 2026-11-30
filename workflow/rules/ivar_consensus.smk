# Reconstrói o genoma consenso utilizando o pileup produzido pelo Samtools e o iVar
rule ivar_consensus:
    input:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
        reference=str(PATHS['viral_reference_fasta']),
    output:
        consensus=str(PATHS['ivar_consensus_results']/"{sample}"/"{sample}.ivar.consensus.fa"),
        quality=str(PATHS['ivar_consensus_results']/"{sample}"/"{sample}.ivar.consensus.qual.txt"),
    params:
        prefix=str(PATHS['ivar_consensus_results']/"{sample}"/"{sample}.ivar.consensus"),
        max_depth=config['ivar']['consensus']['max_depth'],
        min_mapq=config['ivar']['consensus']['min_mapq'],
        min_baseq=config['ivar']['consensus']['min_baseq'],
        allele_freq=config['ivar']['consensus']['allele_freq'],
        min_depth=config['ivar']['consensus']['min_depth'],
        low_depth_char=config['ivar']['consensus']['low_depth_char'],
    threads:
        config['ivar']['consensus']['threads'],
    resources:
        mem_mb=config['ivar']['consensus']['mem_mb'],
    message:
        "Gerando genoma consenso da amostra {wildcards.sample} com iVar"
    log:
        stdout=str(PATHS['ivar_consensus_logs']/"{sample}"/"{sample}_ivar_consensus.stdout.log"),
        stderr=str(PATHS['ivar_consensus_logs']/"{sample}"/"{sample}_ivar_consensus.stderr.log"),
    benchmark:
        str(PATHS['ivar_consensus_benchmarks']/"{sample}"/"{sample}_ivar_consensus.tsv"),
    conda:
        "../envs/ivar.yaml"
    shell:
        # Gera o pileup a partir do BAM e envia sua saída diretamente ao iVar
        "samtools mpileup "
            "-aa "
            "-d {params.max_depth} "
            "-q {params.min_mapq} "
            "-Q {params.min_baseq} "
            "-f {input.reference:q} "
            "{input.bam:q} "
            "2> {log.stderr:q} | "
        
        # Reconstrói a sequência consenso a partir do pileup filtrado
        "ivar consensus "
            "-p {params.prefix:q} "
            "-t {params.allele_freq} "
            "-m {params.min_depth} "
            "-n {params.low_depth_char:q} "
            "> {log.stdout:q} "
            "2>> {log.stderr:q} "
