/*
	File:		ProtocolProto.s

	Contains:	P-class protocol interface structures.

	Written by:	Newton Research Group, 2009.
*/

		.text
		.align	2

/*	The PrivateClassInfo functions that used to be here are now C++, in Protocols.cc */

/* ---------------------------------------------------------------- */

#include "ProtoMacro.s"

/* ---------------------------------------------------------------- */

		.globl	__ZN18CClassInfoRegistry4makeEPKc
		.globl	__ZN18CClassInfoRegistry7destroyEv
		.globl	__ZN18CClassInfoRegistry16registerProtocolEPK10CClassInfoj
		.globl	__ZN18CClassInfoRegistry18deregisterProtocolEPK10CClassInfob
		.globl	__ZNK18CClassInfoRegistry20isProtocolRegisteredEPK10CClassInfob
		.globl	__ZNK18CClassInfoRegistry7satisfyEPKcS1_j
		.globl	__ZNK18CClassInfoRegistry7satisfyEPKcS1_S1_
		.globl	__ZNK18CClassInfoRegistry7satisfyEPKcS1_S1_S1_
		.globl	__ZNK18CClassInfoRegistry7satisfyEPKcS1_ii
		.globl	__ZN18CClassInfoRegistry19updateInstanceCountEPK10CClassInfoi
		.globl	__ZN18CClassInfoRegistry16getInstanceCountEPK10CClassInfo

		.text
		.align	2

MonitorGlue

CClassInfoRegistry_name:
		.asciz	"CClassInfoRegistry"
		.align	2

__ZN18CClassInfoRegistry4makeEPKc:
		New CClassInfoRegistry_name
		ret
__ZN18CClassInfoRegistry7destroyEv:
		MonDelete 1
__ZN18CClassInfoRegistry16registerProtocolEPK10CClassInfoj:
		MonDispatch 2
__ZN18CClassInfoRegistry18deregisterProtocolEPK10CClassInfob:
		MonDispatch 3
__ZNK18CClassInfoRegistry20isProtocolRegisteredEPK10CClassInfob:
		MonDispatch 4
__ZNK18CClassInfoRegistry7satisfyEPKcS1_j:
		MonDispatch 5
__ZNK18CClassInfoRegistry7satisfyEPKcS1_S1_:
		MonDispatch 6
__ZNK18CClassInfoRegistry7satisfyEPKcS1_S1_S1_:
		MonDispatch 7
__ZNK18CClassInfoRegistry7satisfyEPKcS1_ii:
		MonDispatch 8
__ZN18CClassInfoRegistry19updateInstanceCountEPK10CClassInfoi:
		MonDispatch 9
__ZN18CClassInfoRegistry16getInstanceCountEPK10CClassInfo:
		MonDispatch 10
