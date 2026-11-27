# Controle de qualidade das reads processadas pelo Fastp
rule fastqc_fastp:
    input:
        r1=str(PATHS['fastp_results']/"{sample}"/"{sample}_1.fastp.fastq.gz"),
        r2=str(PATHS['fastp_results']/"{sample}"/"{sample}_2.fastp.fastq.gz"),
    output:
        r1=multiext(str(PATHS['fastqc_fastp_results']/"{sample}"/"{sample}_1.fastp_fastqc"), ".html", ".zip"),
        r2=multiext(str(PATHS['fastqc_fastp_results']/"{sample}"/"{sample}_2.fastp_fastqc"), ".html", ".zip"),
    params:
        outdir=str(PATHS['fastqc_fastp_results']/"{sample}"),
    threads:
        config['fastqc']['threads'],
    resources:
        mem_mb=config['fastqc']['mem_mb'],
    message:
        "FastQC das reads processadas pelo Fastp: amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['fastqc_fastp_logs']/"{sample}"/"{sample}_fastqc_fastp.stdout.log"),
        stderr=str(PATHS['fastqc_fastp_logs']/"{sample}"/"{sample}_fastqc_fastp.stderr.log"),
    benchmark:
        str(PATHS['fastqc_fastp_benchmarks']/"{sample}"/"{sample}_fastqc_fastp.tsv"),
    conda:
        "../envs/fastqc.yaml"
    shell:
        "fastqc "
            "{input.r1:q} "
            "{input.r2:q} "
            "--outdir {params.outdir:q} "
            "--threads {threads} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
