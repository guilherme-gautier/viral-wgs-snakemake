# Classificação taxonômica das reads após a depleção do hospedeiro
rule kraken2:
    input:
        r1=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_1.bowtie2_host_depletion.fastq.gz"),
        r2=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_2.bowtie2_host_depletion.fastq.gz"),
    output:
        report=str(PATHS['kraken2_results']/"{sample}"/"{sample}.kraken2.report.txt"),
        output=str(PATHS['kraken2_results']/"{sample}"/"{sample}.kraken2.output.txt"),
    params:
        db=str(PATHS['kraken2_database']),
        confidence=config['kraken2']['confidence'],
    threads:
        config['kraken2']['threads'],
    resources:
        mem_mb=config['kraken2']['mem_mb'],
    message:
        "Classificação taxonômica das reads da amostra {wildcards.sample} com Kraken2"
    log:
        stdout=str(PATHS['kraken2_logs']/"{sample}"/"{sample}_kraken2.stdout.log"),
        stderr=str(PATHS['kraken2_logs']/"{sample}"/"{sample}_kraken2.stderr.log"),
    benchmark:
        str(PATHS['kraken2_benchmarks']/"{sample}"/"{sample}_kraken2.tsv"),
    conda:
        "../envs/kraken2.yaml"
    shell:
        "kraken2 "
            "--db {params.db:q} "
            "--threads {threads} "
            "--paired {input.r1:q} {input.r2:q} "
            "--use-names "
            "--gzip-compressed "
            "--confidence {params.confidence} "
            "--report {output.report:q} "
            "--output {output.output:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
