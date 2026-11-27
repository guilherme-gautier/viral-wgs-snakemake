# Agregação dos resultados de qualidade produzidos pelo Fastp
rule multiqc_fastp:
    input:
        fastp_reports=expand(
            str(PATHS['fastp_results']/"{sample}"/"{sample}.fastp.json"),
            sample=SAMPLES
        ),
    output:
        report=str(PATHS['multiqc_fastp_results']/config['multiqc']['fastp']['filename']),
    params:
        outdir=str(PATHS['multiqc_fastp_results']),
        title=config['multiqc']['fastp']['title'],
        filename=config['multiqc']['fastp']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregando os resultados de qualidade produzidos pelo Fastp.",
    log:
        stdout=str(PATHS['multiqc_fastp_logs']/"multiqc_fastp.stdout.log"),
        stderr=str(PATHS['multiqc_fastp_logs']/"multiqc_fastp.stderr.log"),
    benchmark:
        str(PATHS['multiqc_fastp_benchmarks']/"multiqc_fastp.tsv"),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.fastp_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
