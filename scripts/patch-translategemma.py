"""Allow plain-text prompts and add the missing <end_of_turn> stop token."""
import json, os

d = os.path.expanduser("~/.omlx/models/mlx-community/translategemma-27b-it-8bit/")
p = d + "chat_template.jinja"
s = open(p).read()
marker = "{%- elif (message['role'] == 'user') -%}"
branch = """{%- elif (message['role'] == 'user') and message['content'] is string -%}
        {{ '<start_of_turn>user\\n' + message['content'] | trim }}
    """
if "message['content'] is string -%}" not in s:
    assert s.count(marker) == 1, "template changed, patch by hand"
    open(p, "w").write(s.replace(marker, branch + marker))
for name in ("config.json", "generation_config.json"):
    j = json.load(open(d + name))
    j["eos_token_id"] = [1, 106]
    json.dump(j, open(d + name, "w"), indent=2)
print("patched")
