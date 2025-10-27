#!/bin/bash
for i in es0{1..3} ; do mkdir -p volumes/es$i/data ; done
mkdir -p ./volumes/es-init/certs
