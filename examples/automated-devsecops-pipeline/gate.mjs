import {readFile} from 'node:fs/promises';
export function gate(report) {
  if (!report || !Array.isArray(report.Results)) throw Error('Invalid Trivy report');
  return report.Results.flatMap(r => [...(r.Vulnerabilities || []), ...(r.Misconfigurations || [])])
    .filter(f => ['HIGH','CRITICAL'].includes(f.Severity));
}
if(process.argv[2]) {
  const failures=gate(JSON.parse(await readFile(process.argv[2],'utf8')));
  console.log(JSON.stringify({passed:!failures.length,failures},null,2));
  if(failures.length) process.exitCode=1;
}
