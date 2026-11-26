# Agregando relatórios de controle de qualidade das reads brutas
rule multiqc_raw:
    input:
        fastqc_reports=expand(
            str(PATHS['fastqc_results']/"{sample}"/"{sample}_{read}_fastqc.zip"),
            sample=SAMPLES,
            read=[1, 2]
        ),
    output:
        report=str(PATHS['multiqc_results']/config['multiqc']['raw']['filename']),
    params:
        outdir=str(PATHS['multiqc_results']),
        title=config['multiqc']['raw']['title'],
        filename=config['multiqc']['raw']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Gerando relatório MultiQC dos resultados do FastQC das reads brutas."
    log:
        stdout=str(PATHS['multiqc_logs']/"multiqc_raw.stdout.log"),
        stderr=str(PATHS['multiqc_logs']/"multiqc_raw.stderr.log"),
    benchmark:
        str(PATHS['multiqc_benchmarks']/"multiqc_raw.tsv")
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.fastqc_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
