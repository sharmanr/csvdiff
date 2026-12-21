# Example Makefile, copying the ruby files to RUBDIR
# with a symlink of csvdiff to BINDIR

# BINDIR should be a directory on your path
BINDIR := ${HOME}/bin

# Set RUBYDIR to where you want the ruby files
# If different from BINDIR, then a symlink is made in BINDIR
RUBYDIR := ${HOME}/lib
# RUBYDIR := ${HOME}/bin

default: install

${BINDIR} ${RUBYDIR}:
	mkdir -p $@

LIBS:	${BINDIR} ${RUBYDIR}

install:  ${LIBS}
	cp -p csvdiff ${RUBYDIR}
	cp -p xlsx-to-csv ${BINDIR}
	cp -p arraydiff.rb ${RUBYDIR}
ifneq (${BINDIR},${RUBYDIR})
	(cd ${BINDIR} ; ln -v -s ${RUBYDIR}/csvdiff .)
endif


