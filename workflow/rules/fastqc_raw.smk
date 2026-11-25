# Controle de qualidade das reads brutas
rule fastqc_raw:
    input:
        r1=f"{config['paths']['raw_reads']}/{{sample}}/{{sample}}_1.fastq.gz",
        r2=f"{config['paths']['raw_reads']}/{{sample}}/{{sample}}_2.fastq.gz",
    output:
        r1=multiext(f"{config['paths']['fastqc_results']}/{{sample}}/{{sample}}_1_fastqc", ".html", ".zip"),
        r2=multiext(f"{config['paths']['fastqc_results']}/{{sample}}/{{sample}}_2_fastqc", ".html", ".zip"),
    params:
        outdir=f"{config['paths']['fastqc_results']}/{{sample}}",
    threads:
        config['fastqc']['threads'],
    resources:
        mem_mb=config['fastqc']['mem_mb'],
    message:
        ">>> Executando FastQC nas reads brutas da amostra {wildcards.sample} <<<"
    log:
        stdout=f"{config['paths']['fastqc_logs']}/{{sample}}/{{sample}}_fastqc_raw.stdout.log",
        stderr=f"{config['paths']['fastqc_logs']}/{{sample}}/{{sample}}_fastqc_raw.stderr.log",
    benchmark:
        f"{config['paths']['fastqc_benchmarks']}/{{sample}}/{{sample}}fastqc_raw.tsv",
    conda:
        "../envs/fastqc.yaml"
    shell:
        " fastqc "
            "--threads {threads} "
            "--outdir {params.outdir:q} "
            "{input.r1:q} "
            "{input.r2:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
