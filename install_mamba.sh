#!/bin/bash
# GRACy installer, mamba version.
# Installs Miniforge (which ships mamba) into src/miniforge, then creates the two
# environments GRACy expects, at the same paths as the original installer:
#   src/conda   -> Python 3 tools (GRACy.py runs with src/conda/bin/python)
#   src/conda2  -> Python 2 tools (ragout, mummer, bcftools, lofreq)
# Each environment is solved once, with all packages together, instead of
# one "conda install" per package.

set -u
installationPath=$(pwd)
LOG="$installationPath/src/installation.log"
MAMBA="$installationPath/src/miniforge/bin/mamba"
CHANNELS="-c conda-forge -c bioconda -c yuxiang"

# ---- Create the GRACy.py launcher (unchanged from the original installer) ----
echo "#!"$installationPath"/src/conda/bin/python" >GRACy.py
echo "installationDirectory = \""$installationPath"/\"" >> GRACy.py
echo " " >> GRACy.py
cat GRACy.py ./src/.GRACy_main.py >temp ; mv temp GRACy.py
chmod +x GRACy.py

touch "$LOG"

# ---- Install Miniforge (includes mamba) ----
if test -x "$MAMBA"; then
	echo "Miniforge/mamba already installed"
else
	echo "Downloading Miniforge. Please wait...."
	URL="https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh"
	if command -v wget >/dev/null 2>&1; then
		wget -q -O src/Miniforge3.sh "$URL"
	else
		curl -L -s -o src/Miniforge3.sh "$URL"
	fi
	echo "Installing Miniforge. Please wait...."
	bash src/Miniforge3.sh -b -p ./src/miniforge >> "$LOG" 2>&1
	if test -x "$MAMBA"; then
		echo "Miniforge/mamba successfully installed"
	else
		echo "Miniforge was not installed. Please check $LOG for details"
		exit 1
	fi
fi

# Helper: report whether each package ended up in an environment
check_packages () {
	envPath=$1; shift
	"$MAMBA" list -p "$envPath" > condaList 2>/dev/null
	for pkg in "$@"; do
		if grep -Fq "$pkg" condaList; then
			echo "$pkg was successfully installed"
		else
			echo "$pkg was not installed. Please check $LOG for details"
		fi
	done
	rm -f condaList
}

# ---- Main Python 3 environment (src/conda) ----
if test -x "./src/conda/bin/python"; then
	echo "Main environment (src/conda) already installed"
else
	echo "Creating main environment with mamba. This may take a while...."
	"$MAMBA" create -y -p ./src/conda $CHANNELS \
		python=3.7 \
		pillow numpy matplotlib \
		trim-galore \
		bowtie2=2.3.5.1 tbb=2020.2 \
		bam2fastq=1.1.0 \
		fastuniq=1.1 \
		cutadapt=2.6 \
		pypdf2=1.26.0 \
		reportlab=3.5 \
		biopython=1.76 \
		jellyfish=2.2.10 \
		bwa=0.7.17 \
		prinseq=0.20.4 \
		khmer=3.0.0 \
		seqtk=1.3 \
		spades=3.12 \
		picard=2.21 \
		lastz=1.0.4 \
		perl-perl4-corelibs \
		blast=2.9.0 \
		cd-hit=4.8.1 \
		cap3 \
		bedtools=2.29.2 \
		fastx_toolkit=0.0.14 \
		blat=36 \
		exonerate=2.4 \
		pyqt=5.9.2 \
		varscan=2.4.4 \
		tabix \
		samtools=1.3.1 >> "$LOG" 2>&1

	check_packages ./src/conda pillow numpy matplotlib trim-galore bowtie2 \
		bam2fastq fastuniq cutadapt pypdf2 reportlab biopython jellyfish bwa \
		prinseq khmer seqtk spades picard lastz perl-perl4-corelibs blast \
		cd-hit cap3 bedtools fastx_toolkit blat exonerate pyqt varscan tabix samtools
fi

# ---- Python 2 environment (src/conda2) ----
if test -x "./src/conda2/bin/python"; then
	echo "Python 2 environment (src/conda2) already installed"
else
	echo "Creating Python 2 environment with mamba. This may take a while...."
	"$MAMBA" create -y -p ./src/conda2 $CHANNELS \
		python=2.7 \
		ragout=2.2 \
		mummer \
		bcftools \
		lofreq \
		openblas >> "$LOG" 2>&1

	check_packages ./src/conda2 ragout mummer bcftools lofreq
fi

echo "Installation finished. Full log in $LOG"
