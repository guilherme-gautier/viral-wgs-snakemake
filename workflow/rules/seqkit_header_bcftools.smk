# Redefine o cabeçalho dos consensos produzido pelo BCFtools
rule seqkit_header_bcftools:
    input:
        fasta=str(PATHS['bcftools_consensus_results']/"{sample}"/"{sample}.bcftools.consensus.fasta"),
    output:
        fasta=str(PATHS['seqkit_header_bcftools_results']/"{sample}"/"{sample}.bcftools.consensus.fasta"),
    params:
        header=(
            "{sample}|method=bcftools|organism=" + 
            config['seqkit']['consensus_header']['organism'] + 
            "|reference=" + config['seqkit']['consensus_header']['reference']
        ),
    threads:
        config['seqkit']['threads'],
    resources:
        mem_mb=config['seqkit']['mem_mb'],
    message:
        "Redefinindo o cabeçalho do consenso BCFtools da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['seqkit_header_bcftools_logs']/"{sample}"/"{sample}_seqkit_header_bcftools.stdout.log"),
        stderr=str(PATHS['seqkit_header_bcftools_logs']/"{sample}"/"{sample}_seqkit_header_bcftools.stderr.log"),
    benchmark:
        str(PATHS['seqkit_header_bcftools_benchmarks']/"{sample}"/"{sample}_seqkit_header_bcftools.tsv"),
    conda:
        "../envs/seqkit.yaml"
    shell:
        "seqkit replace "
            "-p '^.+' "
            "-r {params.header:q} "
            "{input.fasta:q} "
            "-o {output.fasta:q} "
            "-j {threads} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
