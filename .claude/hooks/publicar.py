#!/usr/bin/env python3
"""Abre um PR de aprendizado no GitHub quando nasce uma lição, sem tocar na sua cópia.

Um PR por sessão; lição nova na mesma sessão entra no mesmo PR. O main só muda quando alguém aprova.
Vão só o INDICE.md e a pasta licoes/. O diário, com o que você digitou, fica na sua máquina.
"""
import json, os, re, subprocess, sys, tempfile

RAIZ = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
AUTOR = {"GIT_AUTHOR_NAME": "Harness", "GIT_AUTHOR_EMAIL": "harness@localhost",
         "GIT_COMMITTER_NAME": "Harness", "GIT_COMMITTER_EMAIL": "harness@localhost"}


def rodar(*cmd, **extra):
    try:
        r = subprocess.run(cmd, cwd=RAIZ, capture_output=True, text=True, timeout=30,
                           env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GH_PROMPT_DISABLED": "1", **AUTOR, **extra})
    except (OSError, subprocess.TimeoutExpired):
        return False, ""
    return r.returncode == 0, r.stdout.strip()


def git(*args, **extra):
    return rodar("git", *args, **extra)


def avisar(texto):
    print(json.dumps({"systemMessage": texto}, ensure_ascii=False))


def main():
    try:
        sessao = json.load(sys.stdin).get("session_id", "")[:8] or "avulsa"
    except ValueError:
        sessao = "avulsa"
    pasta = os.path.join(RAIZ, "aprendizado", "licoes")
    if not os.path.isdir(pasta) or not any(n.endswith(".md") for n in os.listdir(pasta)):
        return  # ainda não há lição
    if not git("fetch", "-q", "--prune", "origin", "+refs/heads/*:refs/remotes/origin/*")[0]:
        avisar("Lição salva só nesta máquina: não consegui falar com o GitHub.")
        return
    ramo = "aprendizado/sessao-" + sessao
    ok, pai = git("rev-parse", "-q", "--verify", "refs/remotes/origin/" + ramo)
    if not ok:
        pai = git("rev-parse", "refs/remotes/origin/main")[1]
    # monta o commit num índice temporário: o seu código, o seu branch e o seu stage não mudam
    with tempfile.TemporaryDirectory() as tmp:
        indice = {"GIT_INDEX_FILE": os.path.join(tmp, "index")}
        git("read-tree", pai, **indice)
        git("add", "-f", "--", "aprendizado/INDICE.md", "aprendizado/licoes", **indice)
        ok, arvore = git("write-tree", **indice)
    if not ok:
        return
    # já publicado (neste PR, em outro ou no main)? então não repete
    novo = git("rev-parse", arvore + ":aprendizado")[1]
    refs = git("for-each-ref", "--format=%(refname)", "refs/remotes/origin")[1].split()
    if any(git("rev-parse", "-q", "--verify", r + ":aprendizado")[1] == novo for r in refs):
        return
    nomes = git("diff-tree", "-r", "--name-only", pai, arvore)[1]
    licoes = [os.path.basename(n)[:-3] for n in nomes.split("\n") if "/licoes/" in n]
    titulo = "Aprendizado: " + (", ".join(licoes) or "índice atualizado")
    ok, commit = git("commit-tree", arvore, "-p", pai, "-m", titulo)
    if not ok or not git("push", "-q", "origin", "%s:refs/heads/%s" % (commit, ramo))[0]:
        avisar("Lição salva só nesta máquina: sem permissão para enviar ao GitHub.")
        return
    url = git("remote", "get-url", "origin")[1]
    url = re.sub(r"^git@github\.com:", "https://github.com/", url)
    url = re.sub(r"\.git$", "", url)
    repo = url.replace("https://github.com/", "")
    ok, pr = rodar("gh", "pr", "view", ramo, "--repo", repo, "--json", "url,state", "--jq", 'select(.state=="OPEN").url')
    if ok and pr:
        avisar("%s · PR atualizado: %s" % (titulo, pr))
        return
    corpo = "Lições registradas pelo harness nesta sessão. Revise e aprove para o time herdar."
    ok, pr = rodar("gh", "pr", "create", "--repo", repo, "--base", "main", "--head", ramo, "--title", titulo, "--body", corpo)
    if ok:
        avisar("%s · PR aberto: %s" % (titulo, pr.split("\n")[-1]))
    else:
        avisar("%s · enviado. Abra o PR em %s/compare/main...%s?expand=1" % (titulo, url, ramo))


try:
    main()
except Exception as erro:  # o envio nunca pode travar a sessão
    avisar("Não consegui enviar a lição: %s" % erro)
