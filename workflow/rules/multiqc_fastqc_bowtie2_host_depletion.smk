# Agregação dos resultados de qualidade das reads após a depleção do hospedeiro
rule multiqc_fastqc_bowtie2_host_depletion:
    input:
        fastqc_bowtie2_host_depletion_reports=expand(
            str(PATHS['fastqc_bowtie2_host_depletion_results']/"{sample}"/"{sample}_{read}.bowtie2_host_depletion_fastqc.zip"),
            sample=SAMPLES,
            read=[1, 2]
        ),
    output:
        report=str(
            PATHS['multiqc_fastqc_bowtie2_host_depletion_results']/config['multiqc']['fastqc_bowtie2_host_depletion']['filename']
        ),
    params:
        outdir=str(PATHS['multiqc_fastqc_bowtie2_host_depletion_results']),
        title=config['multiqc']['fastqc_bowtie2_host_depletion']['title'],
        filename=config['multiqc']['fastqc_bowtie2_host_depletion']['filename'],
    threads:
        config['multiqc']['threads'],
    resources:
        mem_mb=config['multiqc']['mem_mb'],
    message:
        "Agregando os resultados do FastQC após a depleção do hospedeiro"
    log:
        stdout=str(PATHS['multiqc_fastqc_bowtie2_host_depletion_logs']/"multiqc_fastqc_bowtie2_host_depletion.stdout.log"),
        stderr=str(PATHS['multiqc_fastqc_bowtie2_host_depletion_logs']/"multiqc_fastqc_bowtie2_host_depletion.stderr.log"),
    benchmark:
        str(PATHS['multiqc_fastqc_bowtie2_host_depletion_benchmarks']/"multiqc_fastqc_bowtie2_host_depletion.tsv"),
    conda:
        "../envs/multiqc.yaml"
    shell:
        "multiqc "
            "{input.fastqc_bowtie2_host_depletion_reports:q} "
            "--outdir {params.outdir:q} "
            "--title {params.title:q} "
            "--filename {params.filename:q} "
            "--force "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
