" Syntax for ansible-playbook output / ansible.log (log_path)
if exists('b:current_syntax') | finish | endif

" log_path prefix, with or without a log level (newer ansible-core):
"   "2026-11-17 10:00:00,123 p=123 u=me n=ansible | "
"   "2026-11-17 10:00:00,123 p=123 u=me n=ansible INFO| "
syn match ansLogPrefix  /^\d\{4}-\d\d-\d\d \d\d:\d\d:\d\d,\d\+ p=\d\+ u=\S\+ n=\S\+\( \u\+\)\? \?|/

" Headers
syn match ansPlay      /\<PLAY \[.\{-}\]/
syn match ansPlay      /\<PLAY RECAP\>/
syn match ansTask      /\<\(TASK\|RUNNING HANDLER\) \[.\{-}\]/
syn match ansStars     /\*\{3,}$/

" Per-host results
syn match ansOk        /\<ok: \[[^]]*\]/
syn match ansChanged   /\<changed: \[[^]]*\]/
syn match ansSkipping  /\<skipping: \[[^]]*\]/
syn match ansIncluded  /\<included: .*/
syn match ansFatal     /\<\(fatal\|failed\): \[[^]]*\].*/
syn match ansIgnoring  /\.\.\.ignoring/
syn match ansRescued   /\<rescued: \[[^]]*\]/

" --diff blocks: "--- before[: path]" ... until the first non-diff line
" (only the first line of a block carries the log_path prefix)
syn region ansDiff start=/\(^\|| \)\@<=--- before/ end=/^\ze[^-+@ \\]/ contains=ansDiffDel,ansDiffAdd,ansDiffHunk,ansDiffFile,ansDiffNoEol keepend
syn match ansDiffDel   /^-.*/                          contained
syn match ansDiffAdd   /^+.*/                          contained
syn match ansDiffFile  /\(---\|+++\) \(before\|after\).*/ contained
syn match ansDiffHunk  /^@@ .\{-} @@/                  contained
syn match ansDiffNoEol /^\\ No newline.*/              contained

" ANSI colour codes written into the log (e.g. --diff output: red -, green +, cyan @@).
" The codes are concealed (ftplugin sets conceallevel) and the text between them coloured.
" Any code (resets, bold, unknown colours) is hidden. Defined before the colour regions:
" of items starting at the same column the last defined wins.
syn match ansAnsiCode /\e\[[0-9;]*m/ conceal
hi def link ansAnsiCode Comment
" Optional bold/normal flag: ESC[31m, ESC[0;31m, ESC[1;31m. One line at most.
for [s:code, s:group] in [['31', 'ansDiffDel'], ['32', 'ansDiffAdd'], ['33', 'ansChanged'],
      \ ['34', 'ansTask'], ['35', 'ansDiffHunk'], ['36', 'ansSkipping']]
  exe 'syn region ansAnsi' . s:code . ' matchgroup=ansAnsiCode'
        \ . ' start=/\e\[\%([01];\)\=' . s:code . 'm/ end=/\e\[0\=m/ end=/$/'
        \ . ' oneline concealends contains=ansAnsiCode'
  exe 'hi def link ansAnsi' . s:code . ' ' . s:group
endfor
unlet s:code s:group

" Warnings / errors
syn match ansWarning   /\[\(DEPRECATION \)\?WARNING\]:.*/
syn match ansError     /\<ERROR!.*/

" PLAY RECAP counters
syn match ansRecapOk      /\<ok=\d\+/
syn match ansRecapChanged /\<changed=[1-9]\d*/
syn match ansRecapSkip    /\<\(skipped\|rescued\|ignored\)=[1-9]\d*/
syn match ansRecapBad     /\<\(unreachable\|failed\)=[1-9]\d*/
syn match ansRecapZero    /\<\(changed\|unreachable\|failed\|skipped\|rescued\|ignored\)=0\>/

hi def link ansLogPrefix Comment
hi def link ansStars     Comment
hi def link ansRecapZero Comment
hi def ansPlay      gui=bold guifg=#c0caf5 cterm=bold
hi def ansTask      gui=bold guifg=#7aa2f7 cterm=bold ctermfg=blue
hi def ansOk                 guifg=#9ece6a ctermfg=green
hi def ansRecapOk            guifg=#9ece6a ctermfg=green
hi def ansChanged            guifg=#e0af68 ctermfg=yellow
hi def ansRecapChanged       guifg=#e0af68 ctermfg=yellow
hi def ansSkipping           guifg=#7dcfff ctermfg=cyan
hi def ansRecapSkip          guifg=#7dcfff ctermfg=cyan
hi def ansIncluded           guifg=#7dcfff ctermfg=cyan
hi def ansIgnoring           guifg=#7dcfff ctermfg=cyan
hi def ansRescued            guifg=#bb9af7 ctermfg=magenta
hi def ansFatal     gui=bold guifg=#f7768e cterm=bold ctermfg=red
hi def ansRecapBad  gui=bold guifg=#f7768e cterm=bold ctermfg=red
hi def ansError     gui=bold guifg=#f7768e cterm=bold ctermfg=red
hi def ansWarning            guifg=#ff9e64 ctermfg=magenta

hi def ansDiffAdd            guifg=#9ece6a ctermfg=green
hi def ansDiffDel            guifg=#f7768e ctermfg=red
hi def ansDiffFile  gui=bold guifg=#c0caf5 cterm=bold
hi def ansDiffHunk           guifg=#bb9af7 ctermfg=magenta
hi def link ansDiffNoEol Comment

" diff regions span lines; look back far enough when jumping into a big log
syn sync minlines=200

let b:current_syntax = 'ansiblelog'
