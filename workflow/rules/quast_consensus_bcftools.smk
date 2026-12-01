# Avalia os genomas consenso produzidos pelo BCFtools
rule quast_consensus_bcftools:
    input:
        consensus_fastas=expand(
            str(PATHS['seqkit_header_bcftools_results']/"{sample}"/"{sample}.bcftools.consensus.fasta"),
            sample=SAMPLES
        ),
        reference=str(PATHS['viral_reference_fasta']),
    output:
        report_html=str(PATHS['quast_consensus_bcftools_results']/"report.html"),
        report_tsv=str(PATHS['quast_consensus_bcftools_results']/"report.tsv"),
        report_txt=str(PATHS['quast_consensus_bcftools_results']/"report.txt"),
    params:
        outdir=str(PATHS['quast_consensus_bcftools_results']),
    threads:
        config['quast']['threads'],
    resources:
        mem_mb=config['quast']['mem_mb'],
    message:
        "Avaliando os genomas consenso produzidos pelo BCFtools"
    log:
        stdout=str(PATHS['quast_consensus_bcftools_logs']/"quast_consensus_bcftools.stdout.log"),
        stderr=str(PATHS['quast_consensus_bcftools_logs']/"quast_consensus_bcftools.stderr.log"),
    benchmark:
        str(PATHS['quast_consensus_bcftools_benchmarks']/"quast_consensus_bcftools.tsv"),
    conda:
        "../envs/quast.yaml"
    shell:
        "quast "
            "{input.consensus_fastas:q} "
            "-r {input.reference:q} "
            "-t {threads} "
            "-o {params.outdir:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
