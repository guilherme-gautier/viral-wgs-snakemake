# Agrega os relatórios de classificação taxonômica produzidos pelo Kraken2
rule multiqc_kraken2:
    input:
        kraken2_reports=expand(
            str(PATHS['kraken2_results']/"{sample}"/"{sample}.kraken2.report.txt"),
            sample=SAMPLES
        ),
    output:
        report=str(PATHS['multiqc_kraken2_results']/config['multiqc']['kraken2']['filename']),
    params:
        outdir=str(PATHS['multiqc_kraken2_results']),
        title=config['multiqc']['kraken2']['title'],
        filename=config['multiqc']['kraken2']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregando os relatórios de classificação taxonômica produzidos pelo Kraken2"
    log:
        stdout=str(PATHS['multiqc_kraken2_logs']/"multiqc_kraken2.stdout.log"),
        stderr=str(PATHS['multiqc_kraken2_logs']/"multiqc_kraken2.stderr.log"),
    benchmark:
        str(PATHS['multiqc_kraken2_benchmarks']/"multiqc_kraken2.tsv"),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.kraken2_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
