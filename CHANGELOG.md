# Changelog

## 2026-12-23 - v3.0.5 - Orange Box

Remove error handling logic from unclassified qc fastq_read_stats module. The
logic to handle empty fastq files is now included in the [fastq_read_stats repo](https://github.com/ukhsa-collaboration/gpha-mscape-fastq-read-stats).
Any other errors when running the process will now cause the process to fail
which is the desired behaviour.

### Updated

- Bumped fastq_read_stats container to v3.0.0 which includes updated error handling

### Removes

- read_qc file from unclassified qc module and subworkflow

---

## 2026-12-18 - v3.0.4 - Orange Box

### Fixed

- Revert to old logic to find unclassified reads files by explicitly selecting
  them. This prevents a bug where other read fractions with unclassified in
  the name could be picked up if they are present in a submitted samplesheet.

---

## 2026-12-17 - v3.0.3 - Orange Box

### Fixed

- fastqc_read_stats command corrected as was producing empty files

---

## 2026-12-17 - v3.0.2 - Orange Box

### Updated

- Kraken container to most recent release

### Fixed

- Change container labels from 'latest' to pinned versions so versions of
  containers and the orange box version are explicity linked.

---

## 2026-12-16 - v3.0.1 - Orange Box

### Updated

- Bumped container versions for processes in unclassified_qc module
- Bumped container version for summarise_kraken in ksquared module

### Fixed

- Package metadata for unclassified qc now taken from package metadata
  rather than passing orange box version via CLI.
- Bumped containers correct error handling for the onyx call to get versions in
  ksquared and unclassified qc.

---

## 2026-12-15 - v3.0.0 - Orange Box

Adding k-squared sub-workflow to the orange box

### Added

- K-squared module containing kraken and summarise_kraken processes
- K-squared sub-workflow including handling of single and paired end reads

### Updated

- Updated params.config with default k-squared params
- Workflow orange_box_analyses with k-squared virus and fungi sub-workflows
- Workflow orange_box_analyses with virus and fungi k-squared outputs

---

## 2026-12-15 - v2.0.1 - Orange box

Update to the base.config file

### Changed

- Updated base.config to correctly allocate cpu and memory based on process labels

---

## 2026-11-20 - v2.0.0 - Orange Box

Updated documentation

### Changes

- Bumped version number
- Referenced DEV.md in README.md

### Added

- DEV.md file to describe how to add new analyses into Orange Box.

---

## 2026-11-20 - v1.1.0 - Orange Box

Merging refactor/unclassified-qc with pre-production branch

### Changes

- Converted to more nf native workflow (results combined)
- Removed server, bucket, output directory calls
- Changed input arg to samplesheet (not input)

### Added

- Gatekeep before any onyx interactions

---

## 2026-11-18 - v1.0.5 - Orange Box

Merging refactor/unclassified-qc with pre-production branch

### Changes

- Now handles all sample metadata as a channel
- Outdir is called directly as a param, not passed through workflows/processes

### Added

- Unclassified-qc processes
- Profiles for resources
- Upload of unclassified-qc processes

---

## 2026-11-18 - v1.0.4 - Orange Box

Merging feat/samplesheet with pre-production branch

### Changes

- Combined READMEs
- Renamed funnel to onyx_upload_processes

### Removed

- PORTAL process as nf handles aggregation
- QC and CLASPAR subworkflows as they only call a single process
- Python scripts in bin (no longer used)
- Tests no longer used
- Removed docker file

---

## v1.0.0 - Orange Box

Functioning first release with Claspar and QC modules, and option to run locally without
pushing to Onyx.

### Changes

- added devscape to the profiles
- bumped claspar and QC versions to allow devscape use - now set to latest.
- removed unecessary config lines.
- orange box version is added to json before pushing, and the json is written to a new file (only in production mode, not if `--skip_onyx_upload` used).
- updated to v0.6.7 of the onyx analysis helper in all onyx modules.
- tidied comments from testing and development
- changed param name from 'profile_tables' to 'profiles_json' in line with claspar updates.

### Added

- pipeline_trace file to the nextflow.config
- added (optional) subworkflow for onyx upload
- skip_onyx_upload param added

---

## Pre-v1.0.0 March 2026 - ClasPar

ClasPar the classifier parser and taxa profiler has been added to the orange box.
ClasPar itself is run once, but creates three analyses (Kraken, Sylph and Viraligner), each of which are handled separately.
