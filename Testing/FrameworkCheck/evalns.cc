// evalns <file.ns> -- evaluate a NewtonScript file with Newton.framework and print the result
#include <cstdio>
typedef long Ref;
extern Ref ParseFile(const char * inFilename);
extern "C" void PrintObject(Ref inObj, int indent);
int main(int argc, char ** argv)
{
	if (argc != 2) { fprintf(stderr, "usage: evalns file.ns\n"); return 2; }
	PrintObject(ParseFile(argv[1]), 0);
	printf("\n");
	return 0;
}
