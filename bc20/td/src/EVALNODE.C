/* target: ovr084 */
/* opts: -mm -O -d -Y -Z */
/* EVALNODE.C: works out the tree that the parser of an expression has built */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"

/* works out node NUMBER and all below it. Nothing happens after an error */
void far pascal evaluateNode(char number)
{
	register node *p;
	register int flags;

	if (number == NO_NODE || expressionError != NO_ERROR)
		return;
	p = &nodes[number];
	flags = p->flags;
	switch (p->kind) {
	case NK_OPERAND:
		if (flags & NF_COPROCESSOR) {
			if (p->op == 0x0F)
				p->v.n = freeMemory();
			else if (p->op == 0x10)
				p->v.n = largestFreeBlock();
			break;
		}
		addFrame(p);
		if (flags & NF_MEMBER) {
			member far *m = memberAt(p->at.offset);

			if ((m->bits & 0x50) == 0x50)
				p->flags |= NF_STATIC;
			placeStaticMember(m, &p->at);
			thisType = typeOfObject(&thisObject, p->v.i[0]);
			flags &= ~NF_MEMBER;
		}
		if (flags & NF_BY_ADDRESS) {
			followFarPointer(&p->at);
			flags &= ~NF_BY_ADDRESS;
		}
		if (flags & (NF_MEMORY | NF_REGISTER) && getClassKind(p->type) != TC_FUNCTION)
			loadNodeHere(p, 1);
		break;
	case NK_OPERATOR:
		evaluateNode(p->left);
		if (p->left >= 0) {
			if (p->right >= 0) {
				conditionDepth++;
				if (p->op == OP_LOGICAL_AND || p->op == OP_LOGICAL_OR)
					logicalOperator(number);
				else {
					evaluateNode(p->right);
					if (p->op == OP_ASSIGN)
						applyAssignment(number);
					else if (p->op == OP_DOT) {
						useMemberPointer(number);
						postfixOperatorStep(number);
					} else
						applyTwoOperands(number);
				}
				conditionDepth--;
			} else
				postfixOperatorStep(number);
		} else if (p->right >= 0) {
			evaluateNode(p->right);
			doUnaryOperation(number);
		}
		break;
	case NK_CALL:
		evaluateNode(p->left);
		callNode(number);
		break;
	case NK_CAST:
		evaluateNode(p->right);
		castValue(number);
		break;
	case NK_RETYPE:
		evaluateNode(p->right);
		nodes[p->right].type = p->type;
		*p = nodes[p->right];
		break;
	case NK_CONDITION:
		evaluateNode(p->left);
		chooseOperator(number);
		break;
	case NK_CHECK:
		checkRange(number);
		break;
	}
	p->kind = NK_DONE;
}

/* works out the tree whose top is node NUMBER, with the ++ or -- that is done after it */
void far pascal evaluateTree(char number)
{
	conditionDepth = pendingIncrement = 0;
	evaluateNode(number);
	if (pendingIncrement)
		finishPendingSteps();
	if (language == LANGUAGE_ASM)
		loadWordValue(&nodes[number]);
}
