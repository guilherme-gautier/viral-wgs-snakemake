# Agrega os relatórios de cobertura horizontal produzidos pelo Samtools
rule multiqc_samtools_coverage:
    input:
        samtools_coverage_reports=expand(
            str(PATHS['samtools_coverage_depth_results']/"{sample}"/"{sample}.coverage.tsv"),
            sample=SAMPLES
        ),
    output:
        report=str(PATHS['multiqc_samtools_coverage_results']/config['multiqc']['samtools_coverage']['filename']),
    params:
        outdir=str(PATHS['multiqc_samtools_coverage_results']),
        title=config['multiqc']['samtools_coverage']['title'],
        filename=config['multiqc']['samtools_coverage']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregando os relatórios de cobertura horizontal do Samtools"
    log:
        stdout=str(PATHS['multiqc_samtools_coverage_logs']/"multiqc_samtools_coverage.stdout.log"),
        stderr=str(PATHS['multiqc_samtools_coverage_logs']/"multiqc_samtools_coverage.stderr.log"),
    benchmark:
        str(PATHS['multiqc_samtools_coverage_benchmarks']/'multiqc_samtools_coverage.tsv'),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.samtools_coverage_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
