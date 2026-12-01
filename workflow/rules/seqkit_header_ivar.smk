# Redefine o cabeçalho dos consensos produzido pelo iVar
rule seqkit_header_ivar:
    input:
        fasta=str(PATHS['ivar_consensus_results']/"{sample}"/"{sample}.ivar.consensus.fa"),
    output:
        fasta=str(PATHS['seqkit_header_ivar_results']/"{sample}"/"{sample}.ivar.consensus.fasta"),
    params:
        header=(
            "{sample}|method=ivar|organism=" + 
            config['seqkit']['consensus_header']['organism'] + 
            "|reference=" + config['seqkit']['consensus_header']['reference']
        ),
    threads:
        config['seqkit']['threads'],
    resources:
        mem_mb=config['seqkit']['mem_mb'],
    message:
        "Redefinindo o cabeçalho do consenso iVar da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['seqkit_header_ivar_logs']/"{sample}"/"{sample}_seqkit_header_ivar.stdout.log"),
        stderr=str(PATHS['seqkit_header_ivar_logs']/"{sample}"/"{sample}_seqkit_header_ivar.stderr.log"),
    benchmark:
        str(PATHS['seqkit_header_ivar_benchmarks']/"{sample}"/"{sample}_seqkit_header_ivar.tsv"),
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
