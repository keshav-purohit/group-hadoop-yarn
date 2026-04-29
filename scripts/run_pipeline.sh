#!/bin/bash

echo "🚀 Starting pipeline..."

# Step 1: Build Hadoop
echo "📦 Building Hadoop..."
git clone https://github.com/apache/hadoop.git
cd hadoop
mvn clean package -DskipTests

# Step 2: Find ResourceManager jar
JAR=$(find . -name "*resourcemanager*.jar" | head -n 1)
echo "Using JAR: $JAR"

cd ..

mkdir -p output

# Step 3: Run JavaParser
echo "🔍 Running JavaParser..."
java -Xmx8g -jar /tools/arcade_core_JavaParser.jar \
$JAR \
output/master.rsf \
output/master.fv \
"org.apache.hadoop.yarn"

# Step 4: Filter RSF
echo "✂️ Filtering RSF..."
grep -E "resourcemanager|scheduler|capacity" output/master.rsf > output/filtered.rsf

# Step 5: Run WCA
echo "📊 Running WCA..."
java -jar /tools/arcade_core_clusterer.jar \
algo=WCA \
language=java \
deps=output/filtered.rsf \
measure=UEM \
projname=HadoopYarn \
projversion=1 \
projpath=output/

# Step 6: Run LIMBO
echo "📊 Running LIMBO..."
java -jar /tools/arcade_core_clusterer.jar \
algo=LIMBO \
language=java \
deps=output/filtered.rsf \
measure=IL \
projname=HadoopYarn \
projversion=1 \
projpath=output/

# Step 7: Run ACDC
echo "📊 Running ACDC..."
java -jar /tools/arcade_core-ACDC2.jar \
output/filtered.rsf \
output/acdc.rsf

echo "✅ Done! Check output/ folder"