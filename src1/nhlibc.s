	.file	"nhlibc.c"
	.text
	.globl	___error                        // -- Begin function ___error
	.p2align	2
	.type	___error,@function
___error:                               // @___error
// %bb.0:
	adrp	x0, err_no
	add	x0, x0, :lo12:err_no
	ret
.Lfunc_end0:
	.size	___error, .Lfunc_end0-___error
                                        // -- End function
	.globl	__nh_start                      // -- Begin function __nh_start
	.p2align	2
	.type	__nh_start,@function
__nh_start:                             // @__nh_start
// %bb.0:
	ldr	x9, [x0]
	adrp	x8, environ_
	add	x9, x0, x9, lsl #3
	add	x10, x9, #16
	str	x10, [x8, :lo12:environ_]
	add	x8, x9, #24
.LBB1_1:                                // =>This Inner Loop Header: Depth=1
	ldur	x9, [x8, #-8]
	add	x8, x8, #8
	cbnz	x9, .LBB1_1
// %bb.2:
	adrp	x9, page_size
	b	.LBB1_5
.LBB1_3:                                //   in Loop: Header=BB1_5 Depth=1
	ldr	x10, [x8]
	str	x10, [x9, :lo12:page_size]
.LBB1_4:                                //   in Loop: Header=BB1_5 Depth=1
	add	x8, x8, #16
.LBB1_5:                                // =>This Inner Loop Header: Depth=1
	ldur	x10, [x8, #-8]
	cmp	x10, #6
	b.eq	.LBB1_3
// %bb.6:                               //   in Loop: Header=BB1_5 Depth=1
	cbnz	x10, .LBB1_4
// %bb.7:
	ret
.Lfunc_end1:
	.size	__nh_start, .Lfunc_end1-__nh_start
                                        // -- End function
	.globl	_nh_sys                         // -- Begin function _nh_sys
	.p2align	2
	.type	_nh_sys,@function
_nh_sys:                                // @_nh_sys
// %bb.0:
	mov	x9, x1
	mov	x8, x0
	mov	x1, x2
	mov	x0, x9
	mov	x2, x3
	mov	x3, x4
	mov	x4, x5
	mov	x5, x6
	//APP
	svc	#0
	//NO_APP
	ret
.Lfunc_end2:
	.size	_nh_sys, .Lfunc_end2-_nh_sys
                                        // -- End function
	.globl	__exit                          // -- Begin function __exit
	.p2align	2
	.type	__exit,@function
__exit:                                 // @__exit
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
	sxtw	x9, w0
	mov	x1, xzr
	mov	x2, xzr
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
.LBB3_1:                                // =>This Inner Loop Header: Depth=1
	mov	x0, x9
	mov	w8, #94                         // =0x5e
	//APP
	svc	#0
	//NO_APP
	b	.LBB3_1
.Lfunc_end3:
	.size	__exit, .Lfunc_end3-__exit
                                        // -- End function
	.globl	_getenv                         // -- Begin function _getenv
	.p2align	2
	.type	_getenv,@function
_getenv:                                // @_getenv
// %bb.0:
	adrp	x8, environ_
	ldr	x8, [x8, :lo12:environ_]
	cbz	x8, .LBB4_9
// %bb.1:
	ldr	x9, [x8]
	cbz	x9, .LBB4_9
// %bb.2:
	ldrb	w10, [x0], #1
	b	.LBB4_5
.LBB4_3:                                //   in Loop: Header=BB4_5 Depth=1
	ldrb	w11, [x9]
	cmp	w11, #61
	b.eq	.LBB4_10
.LBB4_4:                                //   in Loop: Header=BB4_5 Depth=1
	ldr	x9, [x8, #8]!
	cbz	x9, .LBB4_9
.LBB4_5:                                // =>This Loop Header: Depth=1
                                        //     Child Loop BB4_7 Depth 2
	cbz	w10, .LBB4_3
// %bb.6:                               //   in Loop: Header=BB4_5 Depth=1
	mov	x11, x0
	mov	w12, w10
.LBB4_7:                                //   Parent Loop BB4_5 Depth=1
                                        // =>  This Inner Loop Header: Depth=2
	ldrb	w13, [x9], #1
	cmp	w12, w13
	b.ne	.LBB4_4
// %bb.8:                               //   in Loop: Header=BB4_7 Depth=2
	ldrb	w12, [x11], #1
	cbnz	w12, .LBB4_7
	b	.LBB4_3
.LBB4_9:
	mov	x0, xzr
	ret
.LBB4_10:
	add	x0, x9, #1
	ret
.Lfunc_end4:
	.size	_getenv, .Lfunc_end4-_getenv
                                        // -- End function
	.globl	_getpagesize                    // -- Begin function _getpagesize
	.p2align	2
	.type	_getpagesize,@function
_getpagesize:                           // @_getpagesize
// %bb.0:
	adrp	x8, page_size
	ldr	w0, [x8, :lo12:page_size]
	ret
.Lfunc_end5:
	.size	_getpagesize, .Lfunc_end5-_getpagesize
                                        // -- End function
	.globl	_write                          // -- Begin function _write
	.p2align	2
	.type	_write,@function
_write:                                 // @_write
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
	mov	w8, #64                         // =0x40
	mov	x3, xzr
	mov	x4, xzr
	sxtw	x0, w0
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB6_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB6_2:
	ret
.Lfunc_end6:
	.size	_write, .Lfunc_end6-_write
                                        // -- End function
	.globl	_close                          // -- Begin function _close
	.p2align	2
	.type	_close,@function
_close:                                 // @_close
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
	mov	w8, #57                         // =0x39
	mov	x1, xzr
	mov	x2, xzr
	sxtw	x0, w0
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB7_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB7_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end7:
	.size	_close, .Lfunc_end7-_close
                                        // -- End function
	.globl	_kill                           // -- Begin function _kill
	.p2align	2
	.type	_kill,@function
_kill:                                  // @_kill
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
                                        // kill: def $w1 killed $w1 def $x1
	mov	w8, #129                        // =0x81
	mov	x2, xzr
	mov	x3, xzr
	sxtw	x0, w0
	sxtw	x1, w1
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB8_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB8_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end8:
	.size	_kill, .Lfunc_end8-_kill
                                        // -- End function
	.globl	_fork                           // -- Begin function _fork
	.p2align	2
	.type	_fork,@function
_fork:                                  // @_fork
// %bb.0:
	mov	w0, #17                         // =0x11
	mov	w8, #220                        // =0xdc
	mov	x1, xzr
	mov	x2, xzr
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB9_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB9_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end9:
	.size	_fork, .Lfunc_end9-_fork
                                        // -- End function
	.globl	_waitpid                        // -- Begin function _waitpid
	.p2align	2
	.type	_waitpid,@function
_waitpid:                               // @_waitpid
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
                                        // kill: def $w2 killed $w2 def $x2
	mov	w8, #260                        // =0x104
	mov	x3, xzr
	mov	x4, xzr
	sxtw	x0, w0
	sxtw	x2, w2
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB10_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB10_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end10:
	.size	_waitpid, .Lfunc_end10-_waitpid
                                        // -- End function
	.globl	_mincore                        // -- Begin function _mincore
	.p2align	2
	.type	_mincore,@function
_mincore:                               // @_mincore
// %bb.0:
	mov	w8, #232                        // =0xe8
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB11_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB11_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end11:
	.size	_mincore, .Lfunc_end11-_mincore
                                        // -- End function
	.globl	_mmap                           // -- Begin function _mmap
	.p2align	2
	.type	_mmap,@function
_mmap:                                  // @_mmap
// %bb.0:
	lsr	w8, w3, #7
	mov	w9, #19                         // =0x13
	lsr	w10, w3, #6
	and	w9, w3, w9
                                        // kill: def $w4 killed $w4 def $x4
                                        // kill: def $w2 killed $w2 def $x2
	and	w8, w8, #0x20
	sxtw	x2, w2
	sxtw	x4, w4
	orr	w3, w8, w9
	mov	w8, #222                        // =0xde
	bfi	w3, w10, #14, #1
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB12_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB12_2:
	ret
.Lfunc_end12:
	.size	_mmap, .Lfunc_end12-_mmap
                                        // -- End function
	.globl	_mprotect                       // -- Begin function _mprotect
	.p2align	2
	.type	_mprotect,@function
_mprotect:                              // @_mprotect
// %bb.0:
                                        // kill: def $w2 killed $w2 def $x2
	mov	w8, #226                        // =0xe2
	mov	x3, xzr
	mov	x4, xzr
	sxtw	x2, w2
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB13_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB13_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end13:
	.size	_mprotect, .Lfunc_end13-_mprotect
                                        // -- End function
	.globl	_sigaction                      // -- Begin function _sigaction
	.p2align	2
	.type	_sigaction,@function
_sigaction:                             // @_sigaction
// %bb.0:
	sub	sp, sp, #32
	ldr	w8, [x1, #12]
	adrp	x9, nh_sigreturn
	add	x9, x9, :lo12:nh_sigreturn
	stp	x9, xzr, [sp, #16]
	mov	w9, #7                          // =0x7
	ldr	x10, [x1]
	lsr	x8, x8, #4
	cmp	w0, #10
	mov	x1, sp
	csel	w9, w9, w0, eq
	mov	x2, xzr
	mov	w3, #8                          // =0x8
	and	x8, x8, #0x4
	sxtw	x0, w9
	mov	x4, xzr
	orr	x8, x8, #0x4000000
	mov	x5, xzr
	stp	x10, x8, [sp]
	mov	w8, #134                        // =0x86
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB14_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB14_2:
                                        // kill: def $w0 killed $w0 killed $x0
	add	sp, sp, #32
	ret
.Lfunc_end14:
	.size	_sigaction, .Lfunc_end14-_sigaction
                                        // -- End function
	.p2align	2                               // -- Begin function nh_sigreturn
	.type	nh_sigreturn,@function
nh_sigreturn:                           // @nh_sigreturn
// %bb.0:
	//APP
	mov	x8, #139                        // =0x8b
	svc	#0
	//NO_APP
.Lfunc_end15:
	.size	nh_sigreturn, .Lfunc_end15-nh_sigreturn
                                        // -- End function
	.globl	_clock_gettime                  // -- Begin function _clock_gettime
	.p2align	2
	.type	_clock_gettime,@function
_clock_gettime:                         // @_clock_gettime
// %bb.0:
	mov	w8, #2                          // =0x2
	cmp	w0, #12
	mov	x2, xzr
	csel	w8, w8, w0, eq
	cmp	w0, #6
	mov	x3, xzr
	csinc	w8, w8, wzr, ne
	mov	x4, xzr
	mov	x5, xzr
	sxtw	x0, w8
	mov	w8, #113                        // =0x71
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB16_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	x0, #-1                         // =0xffffffffffffffff
	str	w8, [x9, :lo12:err_no]
.LBB16_2:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end16:
	.size	_clock_gettime, .Lfunc_end16-_clock_gettime
                                        // -- End function
	.globl	_getrusage                      // -- Begin function _getrusage
	.p2align	2
	.type	_getrusage,@function
_getrusage:                             // @_getrusage
// %bb.0:
                                        // kill: def $w0 killed $w0 def $x0
	mov	w8, #165                        // =0xa5
	mov	x2, xzr
	mov	x3, xzr
	sxtw	x0, w0
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #4095
	b.lo	.LBB17_2
// %bb.1:
	neg	w8, w0
	adrp	x9, err_no
	mov	w0, #-1                         // =0xffffffff
	str	w8, [x9, :lo12:err_no]
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.LBB17_2:
	cbz	w0, .LBB17_4
// %bb.3:
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.LBB17_4:
	ldr	x8, [x1, #32]
	lsl	x8, x8, #10
	str	x8, [x1, #32]
                                        // kill: def $w0 killed $w0 killed $x0
	ret
.Lfunc_end17:
	.size	_getrusage, .Lfunc_end17-_getrusage
                                        // -- End function
	.globl	_memcpy                         // -- Begin function _memcpy
	.p2align	2
	.type	_memcpy,@function
_memcpy:                                // @_memcpy
// %bb.0:
	orr	w8, w1, w0
	tst	x8, #0x7
	b.eq	.LBB18_2
// %bb.1:
	mov	x8, x0
	b	.LBB18_6
.LBB18_2:
	mov	x8, x0
	cmp	x2, #32
	b.lo	.LBB18_4
.LBB18_3:                               // =>This Inner Loop Header: Depth=1
	ldp	x9, x10, [x1, #16]
	sub	x2, x2, #32
	ldr	q0, [x1]
	cmp	x2, #31
	add	x1, x1, #32
	str	q0, [x8]
	stp	x9, x10, [x8, #16]
	add	x8, x8, #32
	b.hi	.LBB18_3
.LBB18_4:
	cmp	x2, #8
	b.lo	.LBB18_6
.LBB18_5:                               // =>This Inner Loop Header: Depth=1
	ldr	x9, [x1], #8
	sub	x2, x2, #8
	cmp	x2, #7
	str	x9, [x8], #8
	b.hi	.LBB18_5
.LBB18_6:
	cbz	x2, .LBB18_8
.LBB18_7:                               // =>This Inner Loop Header: Depth=1
	ldrb	w9, [x1], #1
	subs	x2, x2, #1
	strb	w9, [x8], #1
	b.ne	.LBB18_7
.LBB18_8:
	ret
.Lfunc_end18:
	.size	_memcpy, .Lfunc_end18-_memcpy
                                        // -- End function
	.globl	_memmove                        // -- Begin function _memmove
	.p2align	2
	.type	_memmove,@function
_memmove:                               // @_memmove
// %bb.0:
	cmp	x0, x1
	b.ls	.LBB19_4
// %bb.1:
	add	x8, x1, x2
	cmp	x0, x8
	b.hs	.LBB19_4
// %bb.2:
	sub	x8, x1, #1
	sub	x9, x0, #1
.LBB19_3:                               // =>This Inner Loop Header: Depth=1
	ldrb	w10, [x8, x2]
	subs	x11, x2, #1
	strb	w10, [x9, x2]
	mov	x2, x11
	b.ne	.LBB19_3
	b	.LBB19_12
.LBB19_4:
	orr	w8, w1, w0
	tst	x8, #0x7
	b.eq	.LBB19_6
// %bb.5:
	mov	x8, x0
	b	.LBB19_10
.LBB19_6:
	mov	x8, x0
	cmp	x2, #32
	b.lo	.LBB19_8
.LBB19_7:                               // =>This Inner Loop Header: Depth=1
	ldp	x9, x10, [x1, #16]
	sub	x2, x2, #32
	ldr	q0, [x1]
	cmp	x2, #31
	add	x1, x1, #32
	str	q0, [x8]
	stp	x9, x10, [x8, #16]
	add	x8, x8, #32
	b.hi	.LBB19_7
.LBB19_8:
	cmp	x2, #8
	b.lo	.LBB19_10
.LBB19_9:                               // =>This Inner Loop Header: Depth=1
	ldr	x9, [x1], #8
	sub	x2, x2, #8
	cmp	x2, #7
	str	x9, [x8], #8
	b.hi	.LBB19_9
.LBB19_10:
	cbz	x2, .LBB19_12
.LBB19_11:                              // =>This Inner Loop Header: Depth=1
	ldrb	w9, [x1], #1
	subs	x2, x2, #1
	strb	w9, [x8], #1
	b.ne	.LBB19_11
.LBB19_12:
	ret
.Lfunc_end19:
	.size	_memmove, .Lfunc_end19-_memmove
                                        // -- End function
	.globl	_memset                         // -- Begin function _memset
	.p2align	2
	.type	_memset,@function
_memset:                                // @_memset
// %bb.0:
	cbz	x2, .LBB20_5
// %bb.1:
	and	x8, x0, #0x7
	cbz	x8, .LBB20_5
// %bb.2:
	add	x9, x0, #1
	mov	x8, x0
.LBB20_3:                               // =>This Inner Loop Header: Depth=1
	subs	x2, x2, #1
	strb	w1, [x8], #1
	b.eq	.LBB20_6
// %bb.4:                               //   in Loop: Header=BB20_3 Depth=1
	and	x10, x9, #0x7
	add	x9, x9, #1
	cbnz	x10, .LBB20_3
	b	.LBB20_6
.LBB20_5:
	mov	x8, x0
.LBB20_6:
	cmp	x2, #8
	b.lo	.LBB20_9
// %bb.7:
	and	w9, w1, #0xff
	mov	x10, #72340172838076673         // =0x101010101010101
	mul	x9, x9, x10
.LBB20_8:                               // =>This Inner Loop Header: Depth=1
	sub	x2, x2, #8
	str	x9, [x8], #8
	cmp	x2, #7
	b.hi	.LBB20_8
.LBB20_9:
	cbz	x2, .LBB20_11
.LBB20_10:                              // =>This Inner Loop Header: Depth=1
	subs	x2, x2, #1
	strb	w1, [x8], #1
	b.ne	.LBB20_10
.LBB20_11:
	ret
.Lfunc_end20:
	.size	_memset, .Lfunc_end20-_memset
                                        // -- End function
	.globl	_memset_pattern8                // -- Begin function _memset_pattern8
	.p2align	2
	.type	_memset_pattern8,@function
_memset_pattern8:                       // @_memset_pattern8
// %bb.0:
	mov	x8, xzr
	mov	w9, #7                          // =0x7
.LBB21_1:                               // =>This Inner Loop Header: Depth=1
	ldrb	w10, [x1, x9]
	sub	x9, x9, #1
	cmn	x9, #1
	orr	x8, x10, x8, lsl #8
	b.ne	.LBB21_1
// %bb.2:
	tst	x0, #0x7
	b.ne	.LBB21_5
// %bb.3:
	cmp	x2, #8
	b.lo	.LBB21_5
.LBB21_4:                               // =>This Inner Loop Header: Depth=1
	sub	x2, x2, #8
	str	x8, [x0], #8
	cmp	x2, #7
	b.hi	.LBB21_4
.LBB21_5:
	cbz	x2, .LBB21_8
// %bb.6:
	mov	x8, xzr
.LBB21_7:                               // =>This Inner Loop Header: Depth=1
	and	x9, x8, #0x7
	ldrb	w9, [x1, x9]
	strb	w9, [x0, x8]
	add	x8, x8, #1
	cmp	x2, x8
	b.ne	.LBB21_7
.LBB21_8:
	ret
.Lfunc_end21:
	.size	_memset_pattern8, .Lfunc_end21-_memset_pattern8
                                        // -- End function
	.globl	_memcmp                         // -- Begin function _memcmp
	.p2align	2
	.type	_memcmp,@function
_memcmp:                                // @_memcmp
// %bb.0:
	cbz	x2, .LBB22_3
.LBB22_1:                               // =>This Inner Loop Header: Depth=1
	ldrb	w8, [x0], #1
	ldrb	w9, [x1], #1
	subs	w8, w8, w9
	b.ne	.LBB22_4
// %bb.2:                               //   in Loop: Header=BB22_1 Depth=1
	subs	x2, x2, #1
	b.ne	.LBB22_1
.LBB22_3:
	mov	w8, wzr
.LBB22_4:
	mov	w0, w8
	ret
.Lfunc_end22:
	.size	_memcmp, .Lfunc_end22-_memcmp
                                        // -- End function
	.globl	_memchr                         // -- Begin function _memchr
	.p2align	2
	.type	_memchr,@function
_memchr:                                // @_memchr
// %bb.0:
	cbz	x2, .LBB23_4
// %bb.1:
	and	w8, w1, #0xff
.LBB23_2:                               // =>This Inner Loop Header: Depth=1
	ldrb	w9, [x0]
	cmp	w9, w8
	b.eq	.LBB23_5
// %bb.3:                               //   in Loop: Header=BB23_2 Depth=1
	subs	x2, x2, #1
	add	x0, x0, #1
	b.ne	.LBB23_2
.LBB23_4:
	mov	x0, xzr
.LBB23_5:
	ret
.Lfunc_end23:
	.size	_memchr, .Lfunc_end23-_memchr
                                        // -- End function
	.globl	_strlen                         // -- Begin function _strlen
	.p2align	2
	.type	_strlen,@function
_strlen:                                // @_strlen
// %bb.0:
	mov	x8, xzr
.LBB24_1:                               // =>This Inner Loop Header: Depth=1
	ldrb	w9, [x0, x8]
	add	x8, x8, #1
	cbnz	w9, .LBB24_1
// %bb.2:
	sub	x0, x8, #1
	ret
.Lfunc_end24:
	.size	_strlen, .Lfunc_end24-_strlen
                                        // -- End function
	.globl	_strcmp                         // -- Begin function _strcmp
	.p2align	2
	.type	_strcmp,@function
_strcmp:                                // @_strcmp
// %bb.0:
	ldrb	w8, [x0]
	cbz	w8, .LBB25_4
// %bb.1:
	add	x9, x0, #1
.LBB25_2:                               // =>This Inner Loop Header: Depth=1
	ldrb	w10, [x1]
	cmp	w8, w10
	b.ne	.LBB25_4
// %bb.3:                               //   in Loop: Header=BB25_2 Depth=1
	ldrb	w8, [x9], #1
	add	x1, x1, #1
	cbnz	w8, .LBB25_2
.LBB25_4:
	ldrb	w9, [x1]
	sub	w0, w8, w9
	ret
.Lfunc_end25:
	.size	_strcmp, .Lfunc_end25-_strcmp
                                        // -- End function
	.globl	_malloc                         // -- Begin function _malloc
	.p2align	2
	.type	_malloc,@function
_malloc:                                // @_malloc
// %bb.0:
	mov	w8, #65520                      // =0xfff0
	cmp	x0, x8
	b.ls	.LBB26_3
// %bb.1:
	mov	w8, #4111                       // =0x100f
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	add	x8, x0, x8
	mov	x0, xzr
	mov	x4, #-1                         // =0xffffffffffffffff
	and	x1, x8, #0xfffffffffffff000
	mov	w8, #222                        // =0xde
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	add	x8, x0, #4095
	cmp	x8, #4095
	mov	x8, #-1                         // =0xffffffffffffffff
	b.hi	.LBB26_7
.LBB26_2:
	mov	x0, xzr
	adrp	x8, err_no
	mov	w9, #12                         // =0xc
	str	w9, [x8, :lo12:err_no]
	ret
.LBB26_3:
	add	x8, x0, #16
	mov	x9, #-1                         // =0xffffffffffffffff
	mov	w11, #16                        // =0x10
.LBB26_4:                               // =>This Inner Loop Header: Depth=1
	add	x9, x9, #1
	lsl	x10, x11, x9
	cmp	x10, x8
	b.lo	.LBB26_4
// %bb.5:
	adrp	x8, free_list
	add	x8, x8, :lo12:free_list
	ldr	x0, [x8, x9, lsl #3]
	cbz	x0, .LBB26_8
// %bb.6:
	ldr	x10, [x0, #16]!
	str	x10, [x8, x9, lsl #3]
	ret
.LBB26_7:
	str	x1, [x0]
	mov	x9, x0
	add	x0, x0, #16
	str	x8, [x9, #8]
	ret
.LBB26_8:
	adrp	x11, arena
	adrp	x12, arena_end
	ldr	x8, [x11, :lo12:arena]
	ldr	x13, [x12, :lo12:arena_end]
	add	x14, x8, x10
	cmp	x14, x13
	b.ls	.LBB26_11
// %bb.9:
	mov	x0, xzr
	mov	w8, #222                        // =0xde
	mov	w1, #1048576                    // =0x100000
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #1, lsl #12                 // =4096
	csel	x13, xzr, x0, hi
	str	x13, [x11, :lo12:arena]
	cbz	x13, .LBB26_2
// %bb.10:
	mov	x8, x0
	add	x13, x13, #256, lsl #12         // =1048576
	str	x13, [x12, :lo12:arena_end]
.LBB26_11:
	add	x10, x8, x10
	add	x0, x8, #16
	stp	x9, xzr, [x8]
	str	x10, [x11, :lo12:arena]
	ret
.Lfunc_end26:
	.size	_malloc, .Lfunc_end26-_malloc
                                        // -- End function
	.globl	_free                           // -- Begin function _free
	.p2align	2
	.type	_free,@function
_free:                                  // @_free
// %bb.0:
	cbz	x0, .LBB27_3
// %bb.1:
	ldur	x9, [x0, #-8]
	mov	x8, x0
	sub	x0, x0, #16
	cmn	x9, #1
	b.eq	.LBB27_4
// %bb.2:
	ldur	x9, [x8, #-16]
	adrp	x10, free_list
	add	x10, x10, :lo12:free_list
	ldr	x11, [x10, x9, lsl #3]
	str	x11, [x8]
	str	x0, [x10, x9, lsl #3]
.LBB27_3:
	ret
.LBB27_4:
	ldr	x1, [x0]
	mov	w8, #215                        // =0xd7
	mov	x2, xzr
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	ret
.Lfunc_end27:
	.size	_free, .Lfunc_end27-_free
                                        // -- End function
	.globl	_calloc                         // -- Begin function _calloc
	.p2align	2
	.type	_calloc,@function
_calloc:                                // @_calloc
// %bb.0:
	umulh	x8, x1, x0
	cmp	xzr, x8
	cset	w8, ne
	cbz	x1, .LBB28_2
// %bb.1:
	tbnz	w8, #0, .LBB28_4
.LBB28_2:
	mul	x9, x1, x0
	mov	w8, #65520                      // =0xfff0
	cmp	x9, x8
	b.ls	.LBB28_5
// %bb.3:
	mov	w8, #4111                       // =0x100f
	mov	x0, xzr
	mov	w2, #3                          // =0x3
	add	x8, x9, x8
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	and	x1, x8, #0xfffffffffffff000
	mov	w8, #222                        // =0xde
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	add	x8, x0, #4095
	cmp	x8, #1, lsl #12                 // =4096
	mov	x8, #-1                         // =0xffffffffffffffff
	b.hs	.LBB28_9
.LBB28_4:
	mov	x0, xzr
	adrp	x8, err_no
	mov	w9, #12                         // =0xc
	str	w9, [x8, :lo12:err_no]
	ret
.LBB28_5:
	add	x8, x9, #16
	mov	x10, #-1                        // =0xffffffffffffffff
	mov	w12, #16                        // =0x10
.LBB28_6:                               // =>This Inner Loop Header: Depth=1
	add	x10, x10, #1
	lsl	x11, x12, x10
	cmp	x11, x8
	b.lo	.LBB28_6
// %bb.7:
	adrp	x8, free_list
	add	x8, x8, :lo12:free_list
	ldr	x0, [x8, x10, lsl #3]
	cbz	x0, .LBB28_10
// %bb.8:
	ldr	x11, [x0, #16]!
	str	x11, [x8, x10, lsl #3]
	cbnz	x9, .LBB28_14
	b	.LBB28_18
.LBB28_9:
	mov	x10, x0
	str	x1, [x0]
	add	x0, x0, #16
	str	x8, [x10, #8]
	cbnz	x9, .LBB28_14
	b	.LBB28_18
.LBB28_10:
	adrp	x12, arena
	adrp	x13, arena_end
	ldr	x8, [x12, :lo12:arena]
	ldr	x14, [x13, :lo12:arena_end]
	add	x15, x8, x11
	cmp	x15, x14
	b.ls	.LBB28_13
// %bb.11:
	mov	x0, xzr
	mov	w8, #222                        // =0xde
	mov	w1, #1048576                    // =0x100000
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #1, lsl #12                 // =4096
	csel	x14, xzr, x0, hi
	str	x14, [x12, :lo12:arena]
	cbz	x14, .LBB28_4
// %bb.12:
	mov	x8, x0
	add	x14, x14, #256, lsl #12         // =1048576
	str	x14, [x13, :lo12:arena_end]
.LBB28_13:
	add	x11, x8, x11
	add	x0, x8, #16
	stp	x10, xzr, [x8]
	str	x11, [x12, :lo12:arena]
	cbz	x9, .LBB28_18
.LBB28_14:
	and	x8, x0, #0x7
	cbz	x8, .LBB28_18
// %bb.15:
	add	x10, x0, #1
	mov	x8, x0
.LBB28_16:                              // =>This Inner Loop Header: Depth=1
	subs	x9, x9, #1
	strb	wzr, [x8], #1
	b.eq	.LBB28_19
// %bb.17:                              //   in Loop: Header=BB28_16 Depth=1
	and	x11, x10, #0x7
	add	x10, x10, #1
	cbnz	x11, .LBB28_16
	b	.LBB28_19
.LBB28_18:
	mov	x8, x0
.LBB28_19:
	cmp	x9, #8
	b.lo	.LBB28_21
.LBB28_20:                              // =>This Inner Loop Header: Depth=1
	sub	x9, x9, #8
	str	xzr, [x8], #8
	cmp	x9, #7
	b.hi	.LBB28_20
.LBB28_21:
	cbz	x9, .LBB28_23
.LBB28_22:                              // =>This Inner Loop Header: Depth=1
	subs	x9, x9, #1
	strb	wzr, [x8], #1
	b.ne	.LBB28_22
.LBB28_23:
	ret
.Lfunc_end28:
	.size	_calloc, .Lfunc_end28-_calloc
                                        // -- End function
	.globl	_realloc                        // -- Begin function _realloc
	.p2align	2
	.type	_realloc,@function
_realloc:                               // @_realloc
// %bb.0:
	cbz	x0, .LBB29_5
// %bb.1:
	mov	x9, x0
	mov	w12, #16                        // =0x10
	mov	x8, x0
	ldp	x10, x11, [x9, #-16]!
	lsl	x12, x12, x10
	cmn	x11, #1
	csel	x10, x10, x12, eq
	sub	x11, x10, #16
	cmp	x1, x11
	b.ls	.LBB29_8
// %bb.2:
	mov	w10, #65520                     // =0xfff0
	cmp	x1, x10
	b.ls	.LBB29_13
// %bb.3:
	mov	x10, x8
	mov	w8, #4111                       // =0x100f
	mov	x0, xzr
	add	x8, x1, x8
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	and	x1, x8, #0xfffffffffffff000
	mov	w8, #222                        // =0xde
	mov	x4, #-1                         // =0xffffffffffffffff
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	add	x8, x0, #4095
	cmp	x8, #4095
	mov	x8, #-1                         // =0xffffffffffffffff
	b.ls	.LBB29_7
// %bb.4:
	mov	x12, x0
	str	x1, [x0]
	add	x0, x0, #16
	str	x8, [x12, #8]
	mov	x8, x10
	b	.LBB29_26
.LBB29_5:
	mov	w8, #65520                      // =0xfff0
	cmp	x1, x8
	b.ls	.LBB29_9
// %bb.6:
	mov	w8, #4111                       // =0x100f
	mov	x0, xzr
	mov	w2, #3                          // =0x3
	add	x8, x1, x8
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	and	x1, x8, #0xfffffffffffff000
	mov	w8, #222                        // =0xde
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	add	x8, x0, #4095
	cmp	x8, #4095
	mov	x8, #-1                         // =0xffffffffffffffff
	b.hi	.LBB29_17
.LBB29_7:
	mov	x0, xzr
	adrp	x8, err_no
	mov	w9, #12                         // =0xc
	str	w9, [x8, :lo12:err_no]
	ret
.LBB29_8:
	mov	x0, x8
	ret
.LBB29_9:
	add	x8, x1, #16
	mov	x9, #-1                         // =0xffffffffffffffff
	mov	w11, #16                        // =0x10
.LBB29_10:                              // =>This Inner Loop Header: Depth=1
	add	x9, x9, #1
	lsl	x10, x11, x9
	cmp	x10, x8
	b.lo	.LBB29_10
// %bb.11:
	adrp	x8, free_list
	add	x8, x8, :lo12:free_list
	ldr	x0, [x8, x9, lsl #3]
	cbz	x0, .LBB29_18
// %bb.12:
	ldr	x10, [x0, #16]!
	str	x10, [x8, x9, lsl #3]
	ret
.LBB29_13:
	add	x10, x1, #16
	mov	x12, #-1                        // =0xffffffffffffffff
	mov	w14, #16                        // =0x10
.LBB29_14:                              // =>This Inner Loop Header: Depth=1
	add	x12, x12, #1
	lsl	x13, x14, x12
	cmp	x13, x10
	b.lo	.LBB29_14
// %bb.15:
	adrp	x10, free_list
	add	x10, x10, :lo12:free_list
	ldr	x0, [x10, x12, lsl #3]
	cbz	x0, .LBB29_22
// %bb.16:
	ldr	x13, [x0, #16]!
	str	x13, [x10, x12, lsl #3]
	b	.LBB29_26
.LBB29_17:
	str	x1, [x0]
	mov	x9, x0
	add	x0, x0, #16
	str	x8, [x9, #8]
	ret
.LBB29_18:
	adrp	x11, arena
	adrp	x12, arena_end
	ldr	x8, [x11, :lo12:arena]
	ldr	x13, [x12, :lo12:arena_end]
	add	x14, x8, x10
	cmp	x14, x13
	b.ls	.LBB29_21
// %bb.19:
	mov	x0, xzr
	mov	w8, #222                        // =0xde
	mov	w1, #1048576                    // =0x100000
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #1, lsl #12                 // =4096
	csel	x13, xzr, x0, hi
	str	x13, [x11, :lo12:arena]
	cbz	x13, .LBB29_7
// %bb.20:
	mov	x8, x0
	add	x13, x13, #256, lsl #12         // =1048576
	str	x13, [x12, :lo12:arena_end]
.LBB29_21:
	add	x10, x8, x10
	add	x0, x8, #16
	stp	x9, xzr, [x8]
	str	x10, [x11, :lo12:arena]
	ret
.LBB29_22:
	adrp	x14, arena
	adrp	x15, arena_end
	ldr	x10, [x14, :lo12:arena]
	ldr	x16, [x15, :lo12:arena_end]
	add	x17, x10, x13
	cmp	x17, x16
	b.ls	.LBB29_25
// %bb.23:
	mov	x0, xzr
	mov	x16, x8
	mov	w8, #222                        // =0xde
	mov	w1, #1048576                    // =0x100000
	mov	w2, #3                          // =0x3
	mov	w3, #34                         // =0x22
	mov	x4, #-1                         // =0xffffffffffffffff
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	cmn	x0, #1, lsl #12                 // =4096
	csel	x8, xzr, x0, hi
	str	x8, [x14, :lo12:arena]
	cbz	x8, .LBB29_7
// %bb.24:
	add	x8, x8, #256, lsl #12           // =1048576
	mov	x10, x0
	str	x8, [x15, :lo12:arena_end]
	mov	x8, x16
.LBB29_25:
	add	x13, x10, x13
	add	x0, x10, #16
	stp	x12, xzr, [x10]
	str	x13, [x14, :lo12:arena]
.LBB29_26:
	orr	w10, w0, w8
	tst	x10, #0x7
	b.eq	.LBB29_28
// %bb.27:
	mov	x10, x8
	mov	x12, x0
	b	.LBB29_33
.LBB29_28:
	cmp	x11, #32
	b.lo	.LBB29_38
// %bb.29:
	mov	x12, x0
	mov	x10, x8
.LBB29_30:                              // =>This Inner Loop Header: Depth=1
	ldp	x13, x14, [x10, #16]
	sub	x11, x11, #32
	ldr	q0, [x10]
	cmp	x11, #31
	add	x10, x10, #32
	str	q0, [x12]
	stp	x13, x14, [x12, #16]
	add	x12, x12, #32
	b.hi	.LBB29_30
// %bb.31:
	cmp	x11, #8
	b.lo	.LBB29_33
.LBB29_32:                              // =>This Inner Loop Header: Depth=1
	ldr	x13, [x10], #8
	sub	x11, x11, #8
	cmp	x11, #7
	str	x13, [x12], #8
	b.hi	.LBB29_32
.LBB29_33:
	cbz	x11, .LBB29_35
.LBB29_34:                              // =>This Inner Loop Header: Depth=1
	ldrb	w13, [x10], #1
	subs	x11, x11, #1
	strb	w13, [x12], #1
	b.ne	.LBB29_34
.LBB29_35:
	ldur	x10, [x8, #-8]
	cmn	x10, #1
	b.eq	.LBB29_37
// %bb.36:
	ldur	x10, [x8, #-16]
	adrp	x11, free_list
	add	x11, x11, :lo12:free_list
	ldr	x12, [x11, x10, lsl #3]
	str	x12, [x8]
	str	x9, [x11, x10, lsl #3]
	ret
.LBB29_37:
	mov	x10, x0
	mov	x0, x9
	ldr	x1, [x9]
	mov	w8, #215                        // =0xd7
	mov	x2, xzr
	mov	x3, xzr
	mov	x4, xzr
	mov	x5, xzr
	//APP
	svc	#0
	//NO_APP
	mov	x0, x10
	ret
.LBB29_38:
	mov	x10, x8
	mov	x12, x0
	cmp	x11, #8
	b.hs	.LBB29_32
	b	.LBB29_33
.Lfunc_end29:
	.size	_realloc, .Lfunc_end29-_realloc
                                        // -- End function
	.type	err_no,@object                  // @err_no
	.local	err_no
	.comm	err_no,4,4
	.type	environ_,@object                // @environ_
	.local	environ_
	.comm	environ_,8,8
	.type	page_size,@object               // @page_size
	.data
	.p2align	3, 0x0
page_size:
	.xword	4096                            // 0x1000
	.size	page_size, 8

	.type	free_list,@object               // @free_list
	.local	free_list
	.comm	free_list,104,8
	.type	arena,@object                   // @arena
	.local	arena
	.comm	arena,8,8
	.type	arena_end,@object               // @arena_end
	.local	arena_end
	.comm	arena_end,8,8
	.section	".note.GNU-stack","",@progbits
