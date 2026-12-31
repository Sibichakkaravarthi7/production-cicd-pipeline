import {test} from 'node:test';
import assert from 'node:assert/strict';
import {gate} from './gate.mjs';
test('blocks high vulnerabilities and critical misconfigurations',()=>{
 assert.equal(gate({Results:[{Vulnerabilities:[{Severity:'HIGH'}],Misconfigurations:[{Severity:'CRITICAL'}]}]}).length,2);
});
test('allows clean reports and rejects malformed input',()=>{
 assert.equal(gate({Results:[]}).length,0);
 assert.throws(()=>gate({}));
});
