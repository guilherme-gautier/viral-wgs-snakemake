# Cria o índice FAI da referência FASTA
rule samtools_faidx:
    input:
        reference=str(PATHS['viral_reference_fasta']),
    output:
        fai=str(PATHS['viral_reference_fai']),
    params:
        ""
    threads:
        config['samtools_faidx']['threads'],
    resources:
        mem_mb=config['samtools_faidx']['mem_mb'],
    message:
        "Criando o índice FAI da referência"
    log:
        stdout=str(PATHS['samtools_faidx_logs']/"samtools_faidx.stdout.log"),
        stderr=str(PATHS['samtools_faidx_logs']/"samtools_faidx.stderr.log"),
    benchmark:
        str(PATHS['samtools_faidx_benchmarks']/"samtools_faidx.tsv"),
    conda:
        "../envs/samtools.yaml"
    shell:
        "samtools faidx "
            "{input.reference:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
