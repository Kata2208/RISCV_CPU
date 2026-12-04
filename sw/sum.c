int main(void)
{
    volatile int N = 10;
    int sum = 0;

    for (int i = 1; i <= N; i++) {
        sum += i;
    }

    *(volatile int *)0x10000000 = sum;
    return 0;
}
