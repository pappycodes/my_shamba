import json
from pathlib import Path
from graphify.extract import collect_files, extract

# Load detection results
with open('graphify-out/.graphify_detect.json', 'r', encoding='utf-8') as f:
    detect = json.load(f)
code_files = []
for f in detect.get('files', {}).get('code', []):
    p = Path(f)
    if p.is_dir():
        code_files.extend(collect_files(p))
    else:
        code_files.append(p)
if code_files:
    result = extract(code_files, cache_root=Path('.'))
    Path('graphify-out/.graphify_ast.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(f'AST: {len(result[nodes])} nodes, {len(result[edges])} edges')
else:
    Path('graphify-out/.graphify_ast.json').write_text(json.dumps({'nodes': [], 'edges': [], 'input_tokens': 0, 'output_tokens': 0}, ensure_ascii=False), encoding='utf-8')
    print('No code files - skipping AST extraction')
