# Agregação dos resultados de qualidade das reads processadas pelo Fastp
rule multiqc_fastqc_fastp:
    input:
        fastqc_fastp_reports=expand(
            str(PATHS['fastqc_fastp_results']/"{sample}"/"{sample}_{read}.fastp_fastqc.zip"),
            sample=SAMPLES,
            read=[1, 2]
        ),
    output:
        report=str(PATHS['multiqc_fastqc_fastp_results']/config['multiqc']['fastqc_fastp']['filename']),
    params:
        outdir=str(PATHS['multiqc_fastqc_fastp_results']),
        title=config['multiqc']['fastqc_fastp']['title'],
        filename=config['multiqc']['fastqc_fastp']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregandp os resultados do FastQC das reads processadas pelo Fastp"
    log:
        stdout=str(PATHS['multiqc_fastqc_fastp_logs']/"multiqc_fastqc_fastp.stdout.log"),
        stderr=str(PATHS['multiqc_fastqc_fastp_logs']/"multiqc_fastqc_fastp.stderr.log"),
    benchmark:
        str(PATHS['multiqc_fastqc_fastp_benchmarks']/"multiqc_fastqc_fastp.tsv"),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.fastqc_fastp_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
