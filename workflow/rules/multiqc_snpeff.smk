# Agrega as estatísticas de anotação de variantes produzidas pelo SnpEff
rule multiqc_snpeff:
    input:
        snpeff_reports=expand(
            str(PATHS['snpeff_annotation_results']/"{sample}"/"{sample}.snpeff.csv"),
            sample=SAMPLES
        ),
    output:
        report=str(PATHS['multiqc_snpeff_results']/config['multiqc']['snpeff']['filename']),
    params:
        outdir=str(PATHS['multiqc_snpeff_results']),
        title=config['multiqc']['snpeff']['title'],
        filename=config['multiqc']['snpeff']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregando as estatísticas de anotação de variantes do SnpEff com MultiQC"
    log:
        stdout=str(PATHS['multiqc_snpeff_logs']/"multiqc_snpeff.stdout.log"),
        stderr=str(PATHS['multiqc_snpeff_logs']/"multiqc_snpeff.stderr.log"),
    benchmark:
        str(PATHS['multiqc_snpeff_benchmarks']/"multiqc_snpeff.tsv"),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.snpeff_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
