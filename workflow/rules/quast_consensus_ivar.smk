# Avalia os genomas consenso produzidos pelo iVar
rule quast_consensus_ivar:
    input:
        consensus_fastas=expand(
            str(PATHS['seqkit_header_ivar_results']/"{sample}"/"{sample}.ivar.consensus.fasta"),
            sample=SAMPLES
        ),
        reference=str(PATHS['viral_reference_fasta']),
    output:
        report_html=str(PATHS['quast_consensus_ivar_results']/"report.html"),
        report_tsv=str(PATHS['quast_consensus_ivar_results']/"report.tsv"),
        report_txt=str(PATHS['quast_consensus_ivar_results']/"report.txt"),
    params:
        outdir=str(PATHS['quast_consensus_ivar_results']),
    threads:
        config['quast']['threads'],
    resources:
        mem_mb=config['quast']['mem_mb'],
    message:
        "Avaliando os genomas consenso produzidos pelo iVar"
    log:
        stdout=str(PATHS['quast_consensus_ivar_logs']/"quast_consensus_ivar.stdout.log"),
        stderr=str(PATHS['quast_consensus_ivar_logs']/"quast_consensus_ivar.stderr.log"),
    benchmark:
        str(PATHS['quast_consensus_ivar_benchmarks']/"quast_consensus_ivar.tsv"),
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
